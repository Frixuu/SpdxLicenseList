// SPDX-License-Identifier: Zlib
package spdx;

import haxe.PosInfos;

/**
    This expression is thrown
    when an argument has been provided with a `null` value.
**/
class NullArgumentException extends haxe.exceptions.ArgumentException {

    public function new(argument: String, ?pos: PosInfos) {
        super(argument, '$argument cannot be null', null, pos);
    }
}
