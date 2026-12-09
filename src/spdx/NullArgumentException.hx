// SPDX-License-Identifier: Zlib
package spdx;

import haxe.PosInfos;
import spdx._internal.Polyfill.ArgumentException;

/**
    This expression is thrown
    when an argument has been provided with a `null` value.
**/
class NullArgumentException extends ArgumentException {

    public function new(argument: String, ?pos: PosInfos) {
        super(argument, '$argument cannot be null', null, pos);
    }
}
