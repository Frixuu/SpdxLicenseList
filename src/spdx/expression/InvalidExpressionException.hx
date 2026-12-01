// SPDX-License-Identifier: Zlib
package spdx.expression;

import haxe.Exception;

/**
    This expression is thrown when `mustParse` is called,
    but no valid expression could be parsed.
**/
class InvalidExpressionException extends Exception {

    public function new(message: String) {
        super(message, null, null);
    }
}
