// SPDX-License-Identifier: Zlib
package spdx._internal;

import haxe.ds.ReadOnlyArray;
import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;
import spdx._internal.Stringifier.stringifyExpr;
import spdx._internal.Tokenizer.Token;

using StringTools;

/**
    Tools for parsing tokens into SPDX expressions.
**/
final class Parser {

    private static final PATTERN_IDENTIFIER: EReg = ~/^[a-zA-Z0-9\-\.]{1,}$/;
    
    private static function isValidIdentifier(name: String): Bool {
        return PATTERN_IDENTIFIER.match(name);
    }
    
    private static final PREFIX_DOCUMENT_REF: String = "documentref-";
    
    private static function extractDocumentName(firstPart: String): Null<String> {
    
        if (!firstPart.toLowerCase().startsWith(PREFIX_DOCUMENT_REF)) {
            return null;
        }
        
        final docName = firstPart.substring(PREFIX_DOCUMENT_REF.length);
        return if (isValidIdentifier(docName)) {
            docName;
        } else {
            null;
        };
    }
    
    private static final PREFIX_LICENSE_REF: String = "licenseref-";
    private static final PREFIX_ADDITION_REF: String = "additionref-";
    private static final NONE: String = "none";
    private static final NOASSERTION: String = "noassertion";
    
    @SuppressWarnings("checkstyle:CyclomaticComplexity")
    private static function parseLicenseExpr(name: String, plus: Bool): Null<LicenseExpr> {
    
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
            document = extractDocumentName(parts[0]);
            if (document == null) {
                return null;
            }
        }
        
        var license = parts[if (parts.length == 2) 1 else 0];
        if (!license.toLowerCase().startsWith(PREFIX_LICENSE_REF)) {
            return null;
        }
        license = license.substring(PREFIX_LICENSE_REF.length);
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
            document = extractDocumentName(parts[0]);
            if (document == null) {
                return null;
            }
        }
        
        var exception = parts[if (parts.length == 2) 1 else 0];
        if (!exception.toLowerCase().startsWith(PREFIX_ADDITION_REF)) {
            return null;
        }
        exception = exception.substring(PREFIX_ADDITION_REF.length);
        if (!isValidIdentifier(exception)) {
            return null;
        }
        
        return Custom(document, exception);
    }
    
    /**
        Tries to parse a token stream as a valid SPDX expression.
        @param tokens Grammar tokens.
        @return A valid SPDX expression or an error.
    **/
    @SuppressWarnings("checkstyle:CyclomaticComplexity")
    public static function parse(tokens: ReadOnlyArray<Token>): Result {
    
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
                        return Err(UnclosedParen);
                    } else {
                        final expr = switch parse(tokens.slice(index, indexClose - 1)) {
                            case Ok(expr): expr;
                            case e: return e;
                        };
                        index = indexClose;
                        if (stack.length == 0) {
                            stack.push(expr);
                        } else {
                            switch stack.pop() {
                                case And(left, null):
                                    stack.push(And(left, expr));
                                case Or(left, null):
                                    stack.push(Or(left, expr));
                                case _:
                                    return Err(UnexpectedParen);
                            }
                        }
                    }
                    
                case Token.CloseParen:
                    return Err(UnexpectedParen);
                case Token.OpPlus:
                    return Err(UnexpectedOperatorPlus);
                case Token.OpAnd:
                    switch stack.pop() {
                        case null:
                            return Err(UnexpectedOperatorAnd);
                        case other:
                            @:nullSafety(Off) stack.push(And(other, null));
                    }
                case Token.OpOr:
                    switch stack.pop() {
                        case null:
                            return Err(UnexpectedOperatorOr);
                        case Simple(None), Simple(NoAssertion):
                            return Err(IllegalSpecialIdentifier);
                        case other:
                            @:nullSafety(Off) stack.push(Or(other, null));
                    }
                case Token.OpWith:
                    switch stack.pop() {
                        case null:
                            return Err(UnexpectedOperatorWith);
                        case Simple(None), Simple(NoAssertion):
                            return Err(IllegalSpecialIdentifier);
                        case Simple(license):
                            @:nullSafety(Off) stack.push(With(license, null));
                        case other:
                            return Err(InvalidLicenseExpr(stringifyExpr(other)));
                    }
                case Token.Identifier(name):
                    final orLater = index < tokens.length && tokens[index] == Token.OpPlus;
                    if (orLater) {
                        index += 1;
                    }
                    
                    if (stack.length >= 1) {
                        switch stack.pop() {
                            case And(left, null):
                                final expr = parseLicenseExpr(name, orLater);
                                if (expr == null) return Err(InvalidLicenseExpr(name));
                                stack.push(And(left, Simple(expr)));
                            case Or(left, null):
                                switch parseLicenseExpr(name, orLater) {
                                    case null:
                                        return Err(InvalidLicenseExpr(name));
                                    case None, NoAssertion:
                                        return Err(IllegalSpecialIdentifier);
                                    case other:
                                        stack.push(Or(left, Simple(other)));
                                }
                            case With(license, null):
                                if (orLater) {
                                    return Err(UnexpectedOperatorPlus);
                                }
                                final expr = parseExceptionExpr(name);
                                if (expr == null) {
                                    return Err(InvalidExceptionExpr(name));
                                }
                                stack.push(With(license, expr));
                            case _:
                                return Err(UnexpectedIdentifier(name));
                        }
                    } else {
                        final expr = parseLicenseExpr(name, orLater);
                        if (expr == null) {
                            return Err(InvalidLicenseExpr(name));
                        }
                        stack.push(Simple(expr));
                    }
            }
        }
        
        return switch stack.length {
            case 0:
                Err(Empty);
            case 1:
                switch stack[0] {
                    case With(_, null), And(_, null), Or(_, null):
                        Err(MissingBinopRightOperand);
                    case expr:
                        Ok(expr);
                };
            case _:
                // Should be unreachable, but provide an error message just in case
                final repr = stack.map(e -> Std.string(e)).join(", ");
                Err(Other('unexpected illegal expression. stack (length ${stack.length}): $repr'));
        };
    }
}

/**
    An error that can occur while parsing an expression.
**/
enum Error {

    /**
        There was nothing to parse.
    **/
    Empty;
    
    /**
        The expression ended prematurely, leaving an open parenthesis behind.
    **/
    UnclosedParen;
    
    /**
        The expression ended prematurely, leaving an operator (AND, OR, WITH) behind.
    **/
    MissingBinopRightOperand;
    
    /**
        The parser encountered NONE or NOASSERTION in the context it could not be used.
    **/
    IllegalSpecialIdentifier;
    
    /**
        The parser expected a valid license or special identifier, but got something else.
    **/
    InvalidLicenseExpr(expr: String);
    
    /**
        The parser expected a valid exception, but got something else.
    **/
    InvalidExceptionExpr(expr: String);
    
    /**
        The parser encountered AND where there should be none.
    **/
    UnexpectedOperatorAnd;
    
    /**
        The parser encountered OR where there should be none.
    **/
    UnexpectedOperatorOr;
    
    /**
        The parser encountered WITH where there should be none.
    **/
    UnexpectedOperatorWith;
    
    /**
        The parser encountered + where there should be none.
    **/
    UnexpectedOperatorPlus;
    
    /**
        The parser encountered a parenthesis where there should be none.
    **/
    UnexpectedParen;
    
    /**
        The parser encountered an identifier where there should be none.
    **/
    UnexpectedIdentifier(ident: String);
    
    /**
        A catch-all error that did not fit any other description.
    **/
    Other(message: String);
}

/**
    The internal result of parsing an expression.
**/
enum Result {
    Ok(expr: Expression);
    Err(error: Error);
}
