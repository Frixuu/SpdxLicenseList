# SPDX License List for Haxe

![Test status](https://img.shields.io/github/actions/workflow/status/Frixuu/SpdxLicenseList/test.yml?branch=trunk&label=test)
![Lint status](https://img.shields.io/github/actions/workflow/status/Frixuu/SpdxLicenseList/lint.yml?branch=trunk&label=lint)
[![Coverage](https://img.shields.io/codecov/c/github/Frixuu/SpdxLicenseList/trunk)](https://app.codecov.io/gh/Frixuu/SpdxLicenseList/tree/trunk)

This library provides a partial view of the [SPDX License List](https://spdx.org/licenses/).
Notably, it aims to include canonical names and short identifiers
of all of the licenses on the list, but not their full text.

Current list version: 3.29.0 (2026-09-16).

## Usage

To get basic information about a single license:

```haxe
import spdx.License;

final license1: License = License.MIT;
final license2: Null<License> = License.getById("GPL-3.0-or-later");
final license3: Null<License> = License.getByName("Mozilla Public License 2.0");

trace(license1.name);          // "MIT License"
trace(license1.id);            // "MIT"
trace(license1.isDeprecated);  // false
trace(license1.isOsiApproved); // true
trace(license1.isFsfLibre);    // true
```

To check if an expression is valid and matches your custom criteria:

```haxe
import spdx.Expression;
import spdx.ExpressionTools;

final expr1: Null<Expression> = ExpressionTools.parse("GPL-3.0-only");
final expr2: Null<Expression> = ExpressionTools.parse("MIT OR Apache-2.0");
final expr3: Null<Expression> = ExpressionTools.parse("Beerware WITH Bootloader-exception");

function matches(expr: Null<Expression>): Bool {
    return switch expr {
        case null:
            false;
        case Simple(Listed(license, _)):
            license.isFsfLibre && !license.isDeprecated;
        case Simple(Custom(_, _)), Simple(None), Simple(NoAssertion):
            false;
        case Or(left, right):
            matches(left) || matches(right);
        case And(left, right):
            matches(left) && matches(right);
        case With(licenseExpr, _):
            matches(Expression.Simple(licenseExpr));
    };
}

trace(matches(expr1)); // true
trace(matches(expr2)); // true
trace(matches(expr3)); // false
```

## Notices

"SPDX®" is a registered trademark of the Linux Foundation in the United States.

SPDX specification is provided under ["Creative Commons Attribution License 3.0 Unported"](https://spdx.github.io/spdx-spec/v2.3/creative-commons-attribution-license-3.0-unported/) (SPDX: `CC-BY-3.0`).
