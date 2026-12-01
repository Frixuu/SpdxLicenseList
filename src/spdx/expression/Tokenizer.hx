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

function tokenizeExpr(source: String): Array<Token> {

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
