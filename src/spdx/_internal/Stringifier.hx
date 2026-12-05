// SPDX-License-Identifier: Zlib
package spdx._internal;

import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;

/**
    Tools for stringifying SPDX expressions.
**/
final class Stringifier {

    /**
        Stringifies a license expression.
        @param expr The input expression.
        @return The string representation of that expression.
    **/
    public static function stringifyLicenseExpr(expr: LicenseExpr): String {
        return switch expr {
            case Listed(license, false):
                license.id;
            case Listed(license, true):
                '${license.id}+';
            case Custom(null, license):
                'LicenseRef-$license';
            case Custom(document, license):
                'DocumentRef-$document:LicenseRef-$license';
            case None:
                "NONE";
            case NoAssertion:
                "NOASSERTION";
        };
    }
    
    private static function stringifyExceptionExpr(expr: ExceptionExpr): String {
        return switch expr {
            case Listed(exception):
                exception.id;
            case Custom(null, addition):
                'AdditionRef-$addition';
            case Custom(document, addition):
                'DocumentRef-$document:AdditionRef-$addition';
        };
    }
    
    /**
        Stringifies an expression.
        @param expr The input expression.
        @return The string representation of that expression.
    **/
    public static function stringifyExpr(expr: Expression): String {
        return switch expr {
            case Simple(license):
                stringifyLicenseExpr(license);
            case With(license, null):
                '${stringifyLicenseExpr(license)} WITH';
            case With(license, exception):
                '${stringifyLicenseExpr(license)} WITH ${stringifyExceptionExpr(exception)}';
            case Or(left, null):
                '${stringifyExpr(left)} OR';
            case Or(left, right):
                '${stringifyExpr(left)} OR ${stringifyExpr(right)}';
            case And(left, right):
                final a = switch left {
                    case Or(_, _): '(${stringifyExpr(left)})';
                    case _: stringifyExpr(left);
                };
                final b = switch right {
                    case Or(_, _): '(${stringifyExpr(right)})';
                    case null: "";
                    case _: stringifyExpr(right);
                };
                '$a AND $b';
        }
    }
}
