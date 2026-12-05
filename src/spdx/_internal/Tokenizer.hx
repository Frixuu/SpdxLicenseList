// SPDX-License-Identifier: Zlib
package spdx._internal;

/**
    Tools for tokenizing an SPDX expression.
**/
final class Tokenizer {

    /**
        Tries to convert a string representation of an SPDX expression
        into an equivalent array of grammar tokens.
        @param source The input expression.
        @return The tokenizer result.
    **/
    public static function tokenizeExpr(source: String): TokenizeResult {
    
        final tokens: Array<Token> = [];
        var wasWhitespace: Bool = false;
        var identStart: Null<Int> = null;
        var index: Int = 0;
        
        while (index < source.length) {
        
            final char = source.charCodeAt(index);
            if (identStart != null) @:nullSafety(Off) {
                switch char {
                    case " ".code:
                        final name = source.substring(identStart, index);
                        switch nameToToken(name) {
                            case Token.OpAnd, Token.OpOr, Token.OpWith if (!wasWhitespace):
                                return Err(MissingRequiredWhitespace);
                            case other:
                                tokens.push(other);
                        }
                        identStart = null;
                        wasWhitespace = true;
                    case "(".code:
                        final name = source.substring(identStart, index);
                        switch nameToToken(name) {
                            case Token.OpAnd, Token.OpOr, Token.OpWith:
                                return Err(MissingRequiredWhitespace);
                            case other:
                                tokens.push(other);
                                tokens.push(Token.OpenParen);
                        }
                        identStart = null;
                        wasWhitespace = false;
                    case ")".code:
                        final name = source.substring(identStart, index);
                        switch nameToToken(name) {
                            case Token.OpAnd, Token.OpOr, Token.OpWith:
                                return Err(MissingRequiredWhitespace);
                            case other:
                                tokens.push(other);
                                tokens.push(Token.CloseParen);
                        }
                        identStart = null;
                        wasWhitespace = false;
                    case "+".code:
                        final name = source.substring(identStart, index);
                        switch nameToToken(name) {
                            case Token.Identifier(ident):
                                tokens.push(Token.Identifier(ident));
                                tokens.push(Token.OpPlus);
                            case _:
                                return Err(UnexpectedOperatorPlus);
                        }
                        identStart = null;
                        wasWhitespace = false;
                    case _:
                        // continue reading identifier
                }
            } else {
                switch char {
                    case " ".code:
                        wasWhitespace = true;
                    case "(".code:
                        tokens.push(Token.OpenParen);
                        wasWhitespace = false;
                    case ")".code:
                        tokens.push(Token.CloseParen);
                        wasWhitespace = false;
                    case "+".code:
                        return Err(UnexpectedOperatorPlus);
                    case _:
                        identStart = index;
                }
            }
            
            index += 1;
        }
        
        if (identStart != null) {
            final name = source.substring(identStart);
            tokens.push(nameToToken(name));
        }
        
        return Ok(tokens);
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
}

/**
    Error that occurred while tokenizing an SPDX expression.
**/
enum TokenizeError {
    MissingRequiredWhitespace;
    UnexpectedOperatorPlus;
}

/**
    Result of tokenizing an SPDX expression.
**/
enum TokenizeResult {
    Ok(tokens: Array<Token>);
    Err(error: TokenizeError);
}

/**
    Basic grammatical unit of an SPDX expression.
**/
enum Token {
    Identifier(name: String);
    OpPlus;
    OpAnd;
    OpOr;
    OpWith;
    OpenParen;
    CloseParen;
}
