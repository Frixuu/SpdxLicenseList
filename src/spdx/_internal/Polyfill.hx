// SPDX-License-Identifier: Zlib
package spdx._internal;

#if (haxe >= version("4.2.0"))
/**
    An exception with a position where it was created.
**/
typedef PosException = haxe.exceptions.PosException;
#else

/**
    An exception with a position where it was created.
**/
private class PosExceptionPolyfill extends haxe.Exception {

    /**
        The position where this exception was created.
    **/
    public final posInfos: haxe.PosInfos;
    
    public function new(message: String, ?previous: haxe.Exception, ?pos: haxe.PosInfos) {
        super(message, previous, null);
        this.posInfos = cast pos;
    }
}

/**
    An exception with a position where it was created.
**/
typedef PosException = PosExceptionPolyfill;
#end

#if (haxe >= version("4.2.0"))
/**
    An exception typically thrown when an invalid argument was provided to a function.
**/
typedef ArgumentException = haxe.exceptions.ArgumentException;
#else

/**
    An exception typically thrown when an invalid argument was provided to a function.
**/
private class ArgumentExceptionPolyfill extends PosException {

    /**
        An argument name.
    **/
    public final argument: String;
    
    public function new(
        argument: String,
        message: String,
        ?previous: haxe.Exception,
        ?pos: haxe.PosInfos
    ) {
        super(message, previous, pos);
        this.argument = argument;
    }
}

/**
    An exception typically thrown when an invalid argument was provided to a function.
**/
typedef ArgumentException = ArgumentExceptionPolyfill;
#end
