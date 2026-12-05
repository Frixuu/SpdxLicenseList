// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.Expression.ExceptionExpr;
import spdx.Expression.LicenseExpr;
import spdx.Expression.With;
import spdx.ExpressionTools.parse;
import spdx.License;
import utest.Assert;
import utest.Test;

@:nullSafety(Off)
class ExpressionsWithTest extends Test {

    private static final APACHE_2_0: LicenseExpr = Listed(License.APACHE_2_0, false);
    private static final SWIFT_EXCEPTION: ExceptionExpr = Listed(Exception.SWIFT);
    
    public function test__Operator_WITH_is_case_insensitive() {
        Assert.same(With(APACHE_2_0, SWIFT_EXCEPTION), parse("Apache-2.0 WITH Swift-exception"));
        Assert.same(With(APACHE_2_0, SWIFT_EXCEPTION), parse("Apache-2.0 with Swift-exception"));
        Assert.same(With(APACHE_2_0, SWIFT_EXCEPTION), parse("Apache-2.0 With Swift-exception"));
    }
    
    public function test__Operator_WITH_requires_whitespace_on_both_sides() {
        Assert.isNull(parse("MIT+AND Swift-exception"));
        Assert.isNull(parse("(MIT)AND Swift-exception"));
        Assert.isNull(parse("MIT AND(Swift-exception)"));
    }
    
    public function test__Operator_WITH_cannot_be_used_with_NONE_and_NOASSERTION() {
        Assert.isNull(parse("Apache-2.0 WITH NONE"));
        Assert.isNull(parse("NONE WITH Swift-exception"));
        Assert.isNull(parse("Apache-2.0 WITH NOASSERTION"));
        Assert.isNull(parse("NOASSERTION WITH Swift-exception"));
    }
}
