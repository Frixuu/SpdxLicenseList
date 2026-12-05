// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.Expression.Or;
import spdx.ExpressionTools.parse;
import spdx.License;
import utest.Assert;
import utest.Test;

@:nullSafety(Off)
class ExpressionsOrTest extends Test {

    private static final MIT: Expression = Simple(Listed(License.MIT, false));
    
    public function test__Operator_OR_is_case_insensitive() {
        Assert.same(Or(MIT, MIT), parse("MIT OR MIT"));
        Assert.same(Or(MIT, MIT), parse("MIT or MIT"));
        Assert.same(Or(MIT, MIT), parse("MIT oR MIT"));
        Assert.same(Or(MIT, MIT), parse("MIT Or MIT"));
    }
    
    public function test__Operator_OR_requires_whitespace_on_both_sides() {
        Assert.isNull(parse("MIT+OR MIT"));
        Assert.isNull(parse("(MIT)OR MIT"));
        Assert.isNull(parse("MIT OR(MIT)"));
    }
    
    public function test__Operator_OR_cannot_be_used_with_NONE_and_NOASSERTION() {
        Assert.isNull(parse("MIT OR NONE"));
        Assert.isNull(parse("NONE OR MIT"));
        Assert.isNull(parse("MIT OR NOASSERTION"));
        Assert.isNull(parse("NOASSERTION OR MIT"));
    }
}
