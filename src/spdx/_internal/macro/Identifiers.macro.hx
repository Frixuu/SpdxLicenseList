// SPDX-License-Identifier: Zlib
package spdx._internal.macro;

using StringTools;

/**
    Utilities for creating valid Haxe identifiers out of arbitrary strings.
**/
final class Identifiers {

    private static function sanitizeName(name: String): String {
        final sb = new StringBuf();
        for (i in 0...name.length) {
            final c = name.charCodeAt(i);
            if (c != null
                && ((c >= "a".code && c <= "z".code) || (c >= "A".code && c <= "Z".code)
                    || (c >= "0".code && c <= "9".code) || c == "-".code || c == "_".code
                    || c == " ".code)) {
                sb.addChar(c);
            }
        }
        return sb.toString();
    }
    
    private static function toScreamingSnakeCase(name: String): String {
        final sb = new StringBuf();
        var i = 0;
        for (part in name.replace("-", " ").trim().split(" ")) {
            if (part.length >= 1) {
                if (i > 0) {
                    sb.add("_");
                }
                i += 1;
                sb.add(part.toUpperCase());
            }
        }
        return sb.toString();
    }
    
    private static function mangleName(name: String): String {
    
        var name = sanitizeName(
            name.replace("\"", " ")
                .replace(".", "_")
                .replace("+", " plus ")
                .replace("é", "e")
                .replace("&", "and"));
                
        name = toScreamingSnakeCase(name);
        if (name.charCodeAt(0) >= "0".code && name.charCodeAt(0) <= "9".code) {
            name = "_" + name;
        }
        
        return name;
    }
    
    /**
        Creates a valid Haxe identifier out of a license ID.
        @param id SPDX license ID.
        @return New identifier.
    **/
    public static function makeLicenseIdentifier(id: String): String {
        var name = id;
        if (name.toLowerCase().endsWith("license")) {
            name = name.substr(0, name.length - "license".length);
        }
        return mangleName(name);
    }
    
    /**
        Creates a valid Haxe identifier out of an exception ID.
        @param id SPDX exception ID.
        @return New identifier.
    **/
    public static function makeExceptionIdentifier(id: String): String {
        var name = id;
        name = name.replace("exception", " ");
        return mangleName(name);
    }
}
