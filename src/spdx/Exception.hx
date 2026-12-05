// SPDX-License-Identifier: Zlib
package spdx;

/**
    Exception is a standardized additional text featured on the SPDX License List.

    It can grant exceptions to license conditions or additional permissions.
    It is not a stand-alone license.
**/
#if !macro
@:build(spdx._internal.macro.DataBuilder.generateExceptions())
#end
final class Exception {

    /**
        Full name of the exception.
    **/
    public final name: String;
    
    /**
        An identifier.
    **/
    public final id: String;
    
    /**
        Is this exception discouraged from use?
    **/
    public final isDeprecated: Bool;
    
    /**
        Creates a new license exception object.
    **/
    @:allow(spdx._internal.macro.DataBuilder)
    private function new(name: String, id: String, isDeprecated: Bool) {
        this.name = name;
        this.id = id;
        this.isDeprecated = isDeprecated;
    }
    
    public function toString(): String {
        return this.name;
    }
}
