// SPDX-License-Identifier: Zlib
package spdx;

import haxe.exceptions.ArgumentException;
import spdx.expression.InvalidExpressionException;
import spdx.expression.Parser.parseImpl;
import spdx.expression.Stringifier.stringifyExpr;
import spdx.expression.Tokenizer.tokenizeExpr;

/**
    Utilities for dealing with `spdx.Expression`s.
**/
final class ExpressionTools {

    /**
        Converts an expression to a string.
        @param expr The expression to convert.
        @return The string representation of the expression.
    **/
    public static inline function stringify(expr: Expression): String {
        return stringifyExpr(expr);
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
        
        final tokens = switch tokenizeExpr(source) {
            case Ok(tokens):
                tokens;
            case Err(_):
                return null;
        };
        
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
        
        final tokens = switch tokenizeExpr(source) {
            case Ok(tokens):
                tokens;
            case Err(e):
                throw new InvalidExpressionException('could not tokenize: ${Std.string(e)}');
        };
        
        return switch parseImpl(tokens) {
            case Ok(expr):
                expr;
            case Err(message):
                throw new InvalidExpressionException('could not parse: $message');
        };
    }
}
