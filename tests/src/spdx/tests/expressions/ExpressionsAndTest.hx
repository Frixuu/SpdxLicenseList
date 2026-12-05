// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.Expression.And;
import spdx.ExpressionTools.parse;
import spdx.License;
import utest.Assert;
import utest.Test;

@:nullSafety(Off)
class ExpressionsAndTest extends Test {

    private static final MIT: Expression = Simple(Listed(License.MIT, false));
    private static final NONE: Expression = Simple(None);
    private static final NOASSERTION: Expression = Simple(NoAssertion);
    
    public function test__Operator_AND_is_case_insensitive() {
        Assert.same(And(MIT, MIT), parse("MIT AND MIT"));
        Assert.same(And(MIT, MIT), parse("MIT and MIT"));
        Assert.same(And(MIT, MIT), parse("MIT aNd MIT"));
        Assert.same(And(MIT, MIT), parse("MIT AnD MIT"));
    }
    
    public function test__Operator_AND_requires_whitespace_on_both_sides() {
        Assert.isNull(parse("MIT+AND MIT"));
        Assert.isNull(parse("(MIT)AND MIT"));
        Assert.isNull(parse("MIT AND(MIT)"));
    }
    
    public function test__Operator_AND_can_be_used_with_NONE_and_NOASSERTION() {
        Assert.same(And(MIT, NONE), parse("MIT AND NONE"));
        Assert.same(And(NONE, MIT), parse("NONE AND MIT"));
        Assert.same(And(MIT, NOASSERTION), parse("MIT AND NOASSERTION"));
        Assert.same(And(NOASSERTION, MIT), parse("NOASSERTION AND MIT"));
    }
}
