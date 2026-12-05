// SPDX-License-Identifier: Zlib
package spdx;

import haxe.PosInfos;

#if (haxe >= version("4.2.0"))
/**
    Base exception type in the modern Haxe versions.
**/
private typedef BaseException = haxe.exceptions.ArgumentException;
#else

/**
    Base exception type in the Haxe versions between 4.1.0 and 4.1.5.
**/
private typedef BaseException = haxe.Exception;
#end

/**
    This expression is thrown
    when an argument has been provided with a `null` value.
**/
class NullArgumentException extends BaseException {

    #if (haxe >= version("4.2.0"))
    public function new(argument: String, ?pos: PosInfos) {
        super(argument, '$argument cannot be null', null, pos);
    }
    #else
    
    /**
        An argument name.
    **/
    public final argument: String;
    
    /**
        Position where this exception was created.
    **/
    public final posInfos: PosInfos;
    
    public function new(argument: String, ?pos: PosInfos) {
        super('$argument cannot be null', null, null);
        this.argument = argument;
        this.posInfos = cast pos;
    }
    #end
}
