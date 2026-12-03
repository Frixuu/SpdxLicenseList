// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.Expression.And;
import spdx.License;
import utest.Assert;
import utest.Test;

class ExpressionsAndTest extends Test {

    public function test__AND_operator_is_case_insensitive() {
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("MIT AND MIT")
        );
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("MIT and MIT")
        );
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("MIT aNd MIT")
        );
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("MIT AnD MIT")
        );
    }
    
    public function test__AND_operator_can_be_used_with_NONE_and_NOASSERTION() {
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(None)),
            ExpressionTools.parse("MIT AND NONE")
        );
        Assert.same(
            And(Simple(None), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("NONE AND MIT")
        );
        Assert.same(
            And(Simple(Listed(License.MIT, false)), Simple(NoAssertion)),
            ExpressionTools.parse("MIT AND NOASSERTION")
        );
        Assert.same(
            And(Simple(NoAssertion), Simple(Listed(License.MIT, false))),
            ExpressionTools.parse("NOASSERTION AND MIT")
        );
    }
}
