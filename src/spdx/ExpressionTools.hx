// SPDX-License-Identifier: Zlib
package spdx;

import haxe.ds.ReadOnlyArray;
import haxe.exceptions.ArgumentException;
import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;
import spdx.expression.InvalidExpressionException;

using StringTools;

/**
    Utilities for dealing with `spdx.Expression`s.
**/
final class ExpressionTools {

    private static function stringifyLicenseExpr(expr: LicenseExpr): String {
        return switch expr {
            case Listed(license, orAnyLater):
                if (orAnyLater) {
                    '${license.id}+';
                } else {
                    license.id;
                };
            case Custom(document, license):
                if (document != null) {
                    'DocumentRef-$document:LicenseRef-$license';
                } else {
                    'LicenseRef-$license';
                };
        };
    }
    
    private static function stringifyExceptionExpr(expr: ExceptionExpr): String {
        return switch expr {
            case Listed(exception):
                exception.id;
            case Custom(document, addition):
                if (document != null) {
                    'DocumentRef-$document:AdditionRef-$addition';
                } else {
                    'AdditionRef-$addition';
                };
        };
    }
    
    /**
        Converts an expression to a string.
        @param expr The expression to convert.
        @return The string representation of the expression.
    **/
    public static function stringify(expr: Expression): String {
        return switch expr {
            case Simple(license):
                stringifyLicenseExpr(license);
            case With(license, exception):
                '${stringifyLicenseExpr(license)} WITH ${stringifyExceptionExpr(exception)}';
            case Or(left, right):
                '${stringify(left)} OR ${stringify(right)}';
            case And(left, right):
                final a = if (left.match(Or(_, _))) '(${stringify(left)})' else stringify(left);
                final b = if (right.match(Or(_, _))) '(${stringify(right)})' else stringify(right);
                '$a AND $b';
        }
    }
    
    private static function nameToToken(name: String): Token {
        return switch name.toLowerCase() {
            case "and":
                Token.OpAnd;
            case "or":
                Token.OpOr;
            case "with":
                Token.OpWith;
            case _:
                Token.Identifier(name);
        };
    }
    
    private static function tokenize(source: String): Array<Token> {
    
        final tokens: Array<Token> = [];
        var identStart: Null<Int> = null;
        var index = 0;
        
        while (index < source.length) {
        
            final char = source.charCodeAt(index);
            if (identStart == null) {
                if (char == " ".code) {
                    // ignore whitespace
                } else if (char == "(".code) {
                    tokens.push(Token.OpenParen);
                } else if (char == ")".code) {
                    tokens.push(Token.CloseParen);
                } else {
                    identStart = index;
                }
            } else {
                if (char == " ".code) {
                    final name = source.substring(identStart, index);
                    tokens.push(nameToToken(name));
                    identStart = null;
                } else if (char == "+".code) {
                    final name = source.substring(identStart, index);
                    tokens.push(nameToToken(name));
                    tokens.push(Token.OpPlus);
                    identStart = null;
                } else if (char == ")".code) {
                    final name = source.substring(identStart, index);
                    tokens.push(nameToToken(name));
                    tokens.push(Token.CloseParen);
                    identStart = null;
                }
            }
            
            index += 1;
        }
        
        if (identStart != null) {
            final name = source.substring(identStart);
            tokens.push(nameToToken(name));
        }
        
        return tokens;
    }
    
    /**
        Parses an expression from a string.
        @param source The source string.
        @return The parsed expression, or `null` if the string is not a valid expression.
        @throws ArgumentException if source is null.
    **/
    public static function parse(source: String): Null<Expression> {
    
        if (source == null) {
            throw new ArgumentException("source", "source cannot be null");
        }
        
        final tokens = tokenize(source);
        return switch parseImpl(tokens) {
            case Ok(expr):
                expr;
            case Err(_):
                null;
        };
    }
    
    /**
        Parses an expression from a string.
        @param source The source string.
        @return The parsed expression.
        @throws ArgumentException if source is null.
        @throws InvalidExpressionException if source string is not a valid expression.
    **/
    public static function mustParse(source: String): Expression {
    
        if (source == null) {
            throw new ArgumentException("source", "source cannot be null");
        }
        
        final tokens = tokenize(source);
        return switch parseImpl(tokens) {
            case Ok(expr):
                expr;
            case Err(message):
                throw new InvalidExpressionException(message);
        };
    }
    
    private static final PATTERN_IDENTIFIER: EReg = ~/^[a-zA-Z0-9\-\.]{1,}$/;
    
    private static function isValidIdentifier(name: String): Bool {
        return PATTERN_IDENTIFIER.match(name);
    }
    
    private static final PREFIX_DOCUMENT_REF: String = "documentref-";
    private static final PREFIX_LICENSE_REF: String = "licenseref-";
    private static final PREFIX_ADDITION_REF: String = "additionref-";
    
    private static function parseLicenseExpr(name: String, plus: Bool): Null<LicenseExpr> {
    
        if (!name.toLowerCase().contains(PREFIX_LICENSE_REF)) {
            final license = License.getById(name);
            return if (license != null) {
                Listed(license, plus);
            } else {
                null;
            };
        }
        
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
            if (document.length == 0) {
                return null;
            }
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
        if (license.length == 0) {
            return null;
        }
        if (!isValidIdentifier(license)) {
            return null;
        }
        
        return Custom(document, license);
    }
    
    private static function parseExceptionExpr(name: String): Null<ExceptionExpr> {
    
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
            if (document.length == 0) {
                return null;
            }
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
        if (exception.length == 0) {
            return null;
        }
        if (!isValidIdentifier(exception)) {
            return null;
        }
        
        return Custom(document, exception);
    }
    
    @SuppressWarnings("checkstyle:CyclomaticComplexity")
    private static function parseImpl(tokens: ReadOnlyArray<Token>): ParseResult {
    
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
                            final last = stack.pop();
                            switch last {
                                case Simple(license):
                                    final prev = stringifyLicenseExpr(license);
                                    final now = stringify(expr);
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
                    final lhs = stack.pop();
                    if (lhs != null) {
                        @:nullSafety(Off) stack.push(And(lhs, null));
                    } else {
                        return Err("unexpected AND without left operand");
                    }
                case Token.OpOr:
                    final lhs = stack.pop();
                    if (lhs != null) {
                        @:nullSafety(Off) stack.push(Or(lhs, null));
                    } else {
                        return Err("unexpected OR without left operand");
                    }
                case Token.OpWith:
                    final lhs = stack.pop();
                    switch lhs {
                        case null:
                            return Err("unexpected WITH without left operand");
                        case Simple(license):
                            @:nullSafety(Off) stack.push(With(license, null));
                        case _:
                            return Err(
                                'left operand of WITH was expected to be a license, got $lhs'
                            );
                    }
                case Token.Identifier(name):
                    final orLater = if (index < tokens.length && tokens[index] == Token.OpPlus) {
                        index += 1;
                        true;
                    } else {
                        false;
                    };
                    
                    if (stack.length >= 1) {
                        final last = stack.pop();
                        switch last {
                            case Simple(license):
                                final prev = stringifyLicenseExpr(license);
                                return Err('two identifiers in a row: first $prev, then "$name"');
                            case And(left, null):
                                final expr = parseLicenseExpr(name, orLater);
                                if (expr == null) return Err('"$name" is not a valid license');
                                stack.push(And(left, Simple(expr)));
                            case Or(left, null):
                                final expr = parseLicenseExpr(name, orLater);
                                if (expr == null) return Err('"$name" is not a valid license');
                                stack.push(Or(left, Simple(expr)));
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
        
        return if (stack.length == 1) {
            Ok(stack[0]);
        } else if (stack.length == 0) {
            Err("empty expression");
        } else {
            final repr = stack.map(e -> Std.string(e)).join(", ");
            Err('unexpected end of expression. stack (length ${stack.length}): $repr');
        };
    }
}

/**
    The internal result of parsing an expression.
**/
private enum ParseResult {
    Ok(expr: Expression);
    Err(message: String);
}

/**
    Basic grammatical unit of an SPDX expression.
**/
private enum Token {
    Identifier(name: String);
    OpPlus;
    OpAnd;
    OpOr;
    OpWith;
    OpenParen;
    CloseParen;
}
