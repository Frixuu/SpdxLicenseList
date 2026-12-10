// SPDX-License-Identifier: Zlib
package spdx;

import spdx._internal.Parser;
import spdx._internal.Stringifier;
import spdx._internal.Tokenizer;

/**
    Utilities for dealing with `spdx.Expression`s.
**/
final class ExpressionTools {

    /**
        Converts an expression to a string.
        @param expr The expression to convert.
        @return The string representation of the expression.
    **/
    public static function stringify(expr: Expression): String {
    
        if (expr == null) {
            throw new NullArgumentException("expr");
        }
        
        return Stringifier.stringifyExpr(expr);
    }
    
    /**
        Parses an expression from a string.
        @param source The source string.
        @return The parsed expression, or `null` if the string is not a valid expression.
        @throws NullArgumentException if source is null.
    **/
    public static function parse(source: String): Null<Expression> {
    
        if (source == null) {
            throw new NullArgumentException("source");
        }
        
        final tokens = switch Tokenizer.tokenize(source) {
            case Ok(tokens):
                tokens;
            case Err(_):
                return null;
        };
        
        return switch Parser.parse(tokens) {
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
        @throws NullArgumentException if source is null.
        @throws InvalidExpressionException if source string is not a valid expression.
    **/
    public static function mustParse(source: String): Expression {
    
        if (source == null) {
            throw new NullArgumentException("source");
        }
        
        final tokens = switch Tokenizer.tokenize(source) {
            case Ok(tokens):
                tokens;
            case Err(e):
                throw new InvalidExpressionException('could not tokenize: ${Std.string(e)}');
        };
        
        return switch Parser.parse(tokens) {
            case Ok(expr):
                expr;
            case Err(message):
                throw new InvalidExpressionException('could not parse: $message');
        };
    }
}
