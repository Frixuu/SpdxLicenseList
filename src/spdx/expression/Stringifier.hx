// SPDX-License-Identifier: Zlib
package spdx.expression;

import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;

function stringifyLicenseExpr(expr: LicenseExpr): String {
    return switch expr {
        case Listed(license, orAnyLater):
            if (orAnyLater) {
                '${license.id}+';
            } else {
                license.id;
            };
        case Custom(document, license):
            if (document != null) {
                'DocumentRef-$document:LicenseRef-$license';
            } else {
                'LicenseRef-$license';
            };
    };
}

private function stringifyExceptionExpr(expr: ExceptionExpr): String {
    return switch expr {
        case Listed(exception):
            exception.id;
        case Custom(document, addition):
            if (document != null) {
                'DocumentRef-$document:AdditionRef-$addition';
            } else {
                'AdditionRef-$addition';
            };
    };
}

function stringifyExpr(expr: Expression): String {
    return switch expr {
        case Simple(license):
            stringifyLicenseExpr(license);
        case With(license, exception):
            '${stringifyLicenseExpr(license)} WITH ${stringifyExceptionExpr(exception)}';
        case Or(left, right):
            '${stringifyExpr(left)} OR ${stringifyExpr(right)}';
        case And(left, right):
            final a = switch left {
                case Or(_, _): '(${stringifyExpr(left)})';
                case _: stringifyExpr(left);
            };
            final b = switch right {
                case Or(_, _): '(${stringifyExpr(right)})';
                case _: stringifyExpr(right);
            };
            '$a AND $b';
    }
}
