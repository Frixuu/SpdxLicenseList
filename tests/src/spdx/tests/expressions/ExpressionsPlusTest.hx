// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.Expression;
import spdx.ExpressionTools.parse;
import spdx.License;
import utest.Assert;
import utest.Test;

@:nullSafety(Off)
class ExpressionsPlusTest extends Test {

    public function test__Operator_PLUS_requires_listed_license_ID() {
        Assert.same(Expression.Simple(Listed(License.MIT, true)), parse("MIT+"));
        Assert.same(Expression.Simple(Listed(License.ZLIB, true)), parse("Zlib+"));
        Assert.isNull(parse("+"));
        Assert.isNull(parse("Foo+"));
        Assert.isNull(parse("LicenseRef-Foo+"));
        Assert.isNull(parse("NONE+"));
        Assert.isNull(parse("NOASSERTION+"));
    }
    
    public function test__Operator_PLUS_cannot_be_preceded_by_whitespace() {
        Assert.isNull(parse("MIT +"));
    }
}
