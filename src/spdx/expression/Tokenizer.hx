// SPDX-License-Identifier: Zlib
package spdx.expression;

private function nameToToken(name: String): Token {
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

function tokenizeExpr(source: String): TokenizeResult {

    final tokens: Array<Token> = [];
    var identStart: Null<Int> = null;
    var index: Int = 0;
    
    while (index < source.length) {
    
        final char = source.charCodeAt(index);
        if (identStart != null) @:nullSafety(Off) {
            switch char {
                case " ".code:
                    final name = source.substring(identStart, index);
                    final token = nameToToken(name);
                    tokens.push(token);
                    identStart = null;
                case "(".code:
                    final name = source.substring(identStart, index);
                    final token = nameToToken(name);
                    tokens.push(token);
                    tokens.push(Token.OpenParen);
                    identStart = null;
                case ")".code:
                    final name = source.substring(identStart, index);
                    final token = nameToToken(name);
                    tokens.push(token);
                    tokens.push(Token.CloseParen);
                    identStart = null;
                case "+".code:
                    final name = source.substring(identStart, index);
                    switch nameToToken(name) {
                        case Token.Identifier(ident):
                            tokens.push(Token.Identifier(ident));
                            tokens.push(Token.OpPlus);
                        case _:
                            return Err(TokenizeResultError.UnexpectedOperatorPlus);
                    }
                    identStart = null;
                case _:
                    // continue reading identifier
            }
        } else {
            switch char {
                case " ".code:
                    // ignore whitespace
                case "(".code:
                    tokens.push(Token.OpenParen);
                case ")".code:
                    tokens.push(Token.CloseParen);
                case "+".code:
                    return Err(TokenizeResultError.UnexpectedOperatorPlus);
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

/**
    Error that occurred while tokenizing an SPDX expression.
**/
enum TokenizeResultError {
    MissingRequiredWhitespace;
    UnexpectedOperatorPlus;
    Other(message: String);
}

/**
    Result of tokenizing an SPDX expression.
**/
enum TokenizeResult {
    Ok(tokens: Array<Token>);
    Err(error: TokenizeResultError);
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
