// SPDX-License-Identifier: Zlib
package spdx.expression;

import haxe.ds.ReadOnlyArray;
import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;
import spdx.expression.Stringifier.stringifyExpr;
import spdx.expression.Stringifier.stringifyLicenseExpr;
import spdx.expression.Tokenizer.Token;

using StringTools;

private final PATTERN_IDENTIFIER: EReg = ~/^[a-zA-Z0-9\-\.]{1,}$/;

private function isValidIdentifier(name: String): Bool {
    return PATTERN_IDENTIFIER.match(name);
}

private final PREFIX_DOCUMENT_REF: String = "documentref-";
private final PREFIX_LICENSE_REF: String = "licenseref-";
private final PREFIX_ADDITION_REF: String = "additionref-";
private final NONE: String = "none";
private final NOASSERTION: String = "noassertion";

private function parseLicenseExpr(name: String, plus: Bool): Null<LicenseExpr> {

    if (name.length == NONE.length && name.toLowerCase() == NONE) {
        return if (plus) {
            null; // Invalid in this context
        } else {
            None;
        };
    }
    
    if (name.length == NOASSERTION.length && name.toLowerCase() == NOASSERTION) {
        return if (plus) {
            null; // Invalid in this context
        } else {
            NoAssertion;
        };
    }
    
    // No short license ID will have the "LicenseRef-" prefix
    if ((name.length <= PREFIX_LICENSE_REF.length)
        || (!name.toLowerCase().contains(PREFIX_LICENSE_REF))) {
        final license = License.getById(name);
        return if (license != null) {
            Listed(license, plus);
        } else {
            null;
        };
    }
    
    // Plus operator is not allowed for custom license references
    if (plus) {
        return null;
    }
    
    final parts = name.split(":");
    if (parts.length > 2) {
        return null;
    }
    
    var document: Null<String> = null;
    if (parts.length == 2) {
        document = parts[0];
        if (!document.toLowerCase().startsWith(PREFIX_DOCUMENT_REF)) {
            return null;
        }
        document = document.substring(PREFIX_DOCUMENT_REF.length);
        if (!isValidIdentifier(document)) {
            return null;
        }
    }
    
    var license = if (parts.length == 2) {
        parts[1];
    } else {
        parts[0];
    };
    if (!license.toLowerCase().startsWith(PREFIX_LICENSE_REF)) {
        return null;
    }
    license = license.substring(PREFIX_LICENSE_REF.length);
    if (!isValidIdentifier(license)) {
        return null;
    }
    
    return Custom(document, license);
}

private function parseExceptionExpr(name: String): Null<ExceptionExpr> {

    if (!name.toLowerCase().contains(PREFIX_ADDITION_REF)) {
        final exception = Exception.getById(name);
        return if (exception != null) {
            Listed(exception);
        } else {
            null;
        };
    }
    
    final parts = name.split(":");
    if (parts.length > 2) {
        return null;
    }
    
    var document: Null<String> = null;
    if (parts.length == 2) {
        document = parts[0];
        if (!document.toLowerCase().startsWith(PREFIX_DOCUMENT_REF)) {
            return null;
        }
        document = document.substring(PREFIX_DOCUMENT_REF.length);
        if (!isValidIdentifier(document)) {
            return null;
        }
    }
    
    var exception = if (parts.length == 2) {
        parts[1];
    } else {
        parts[0];
    };
    if (!exception.toLowerCase().startsWith(PREFIX_ADDITION_REF)) {
        return null;
    }
    exception = exception.substring(PREFIX_ADDITION_REF.length);
    if (!isValidIdentifier(exception)) {
        return null;
    }
    
    return Custom(document, exception);
}

@SuppressWarnings("checkstyle:CyclomaticComplexity")
function parseImpl(tokens: ReadOnlyArray<Token>): ParseResult {

    var index = 0;
    final stack: Array<Expression> = [];
    
    while (index < tokens.length) {
    
        final token = tokens[index];
        index += 1;
        
        switch token {
            case Token.OpenParen:
                var depth = 1;
                var indexClose = index;
                while (indexClose < tokens.length) {
                    final next = tokens[indexClose];
                    indexClose += 1;
                    switch next {
                        case Token.OpenParen:
                            depth += 1;
                        case Token.CloseParen:
                            depth -= 1;
                            if (depth == 0) {
                                break;
                            }
                        case _:
                    }
                }
                if (depth != 0) {
                    return Err("unclosed parenthesis");
                } else {
                    final expr = switch parseImpl(tokens.slice(index, indexClose - 1)) {
                        case Ok(expr): expr;
                        case Err(message): return Err(message);
                    };
                    index = indexClose;
                    if (stack.length == 0) {
                        stack.push(expr);
                    } else {
                        switch stack.pop() {
                            case Simple(license):
                                final prev = stringifyLicenseExpr(license);
                                final now = stringifyExpr(expr);
                                return Err('unexpected parenthesis: first $prev, then ($now)');
                            case And(left, null):
                                stack.push(And(left, expr));
                            case Or(left, null):
                                stack.push(Or(left, expr));
                            case _:
                                return Err('unexpected parenthesis $expr');
                        }
                    }
                }
                
            case Token.CloseParen:
                return Err("unexpected closing parenthesis");
            case Token.OpPlus:
                return Err("unexpected binop +");
            case Token.OpAnd:
                switch stack.pop() {
                    case null:
                        return Err("unexpected AND without left operand");
                    case other:
                        @:nullSafety(Off) stack.push(And(other, null));
                }
            case Token.OpOr:
                switch stack.pop() {
                    case null:
                        return Err("unexpected OR without left operand");
                    case Simple(None), Simple(NoAssertion):
                        return Err("OR cannot be used with NONE or NOASSERTION");
                    case other:
                        @:nullSafety(Off) stack.push(Or(other, null));
                }
            case Token.OpWith:
                switch stack.pop() {
                    case null:
                        return Err("unexpected WITH without left operand");
                    case Simple(None), Simple(NoAssertion):
                        return Err("WITH cannot be used with NONE or NOASSERTION");
                    case Simple(license):
                        @:nullSafety(Off) stack.push(With(license, null));
                    case other:
                        return Err('left operand of WITH was expected to be a license, got $other');
                }
            case Token.Identifier(name):
                final orLater = index < tokens.length && tokens[index] == Token.OpPlus;
                if (orLater) {
                    index += 1;
                }
                
                if (stack.length >= 1) {
                    switch stack.pop() {
                        case Simple(license):
                            final prev = stringifyLicenseExpr(license);
                            return Err('two identifiers in a row: first $prev, then "$name"');
                        case And(left, null):
                            final expr = parseLicenseExpr(name, orLater);
                            if (expr == null) return Err('"$name" is not a valid license');
                            stack.push(And(left, Simple(expr)));
                        case Or(left, null):
                            switch parseLicenseExpr(name, orLater) {
                                case null:
                                    return Err('"$name" is not a valid license');
                                case None, NoAssertion:
                                    return Err("OR cannot be used with NONE or NOASSERTION");
                                case other:
                                    stack.push(Or(left, Simple(other)));
                            }
                        case With(license, null):
                            if (orLater) {
                                return Err('unexpected binop + after exception name "$name"');
                            }
                            final expr = parseExceptionExpr(name);
                            if (expr == null) {
                                return Err('$name is not a valid exception');
                            }
                            stack.push(With(license, expr));
                        case _:
                            return Err('unexpected identifier "$name"');
                    }
                } else {
                    final expr = parseLicenseExpr(name, orLater);
                    if (expr == null) {
                        return Err('"$name" is not a valid license');
                    }
                    stack.push(Simple(expr));
                }
        }
    }
    
    return switch stack.length {
        case 0:
            Err("empty expression");
        case 1:
            switch stack[0] {
                case With(_, null), And(_, null), Or(_, null):
                    Err("unexpected end of expression, missing right operand");
                case expr:
                    Ok(expr);
            };
        case _:
            // Should be unreachable, but provide an error message just in case
            final repr = stack.map(e -> Std.string(e)).join(", ");
            Err('unexpected illegal expression. stack (length ${stack.length}): $repr');
    };
}

/**
    The internal result of parsing an expression.
**/
private enum ParseResult {
    Ok(expr: Expression);
    Err(message: String);
}
