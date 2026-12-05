// SPDX-License-Identifier: Zlib
package spdx._internal.macro;

import haxe.macro.Expr.MetadataEntry;
import haxe.macro.Expr.Position;

/**
    Utilities for creating metadata nodes.
**/
final class Metas {

    /**
        Creates a new meta expression for `@:deprecated`.
        @param position Position of the expression.
        @return New metadata entry.
    **/
    public static function deprecated(position: Position): MetadataEntry {
        return {
            pos: position,
            name: ":deprecated",
            params: [],
        };
    }
    
    /**
        Creates a new meta expression for `@:haxe.warning("-WDeprecated")`.
        @param position Position of the expression.
        @return New metadata entry.
    **/
    public static function suppressDeprecated(position: Position): MetadataEntry {
        return {
            pos: position,
            name: ":haxe.warning",
            params: [
                {expr: EConst(CString("-WDeprecated")), pos: position}
            ],
        };
    }
}
