// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import haxe.exceptions.ArgumentException;
import spdx.Exception;
import spdx.Expression.And;
import spdx.Expression.LicenseExpr;
import spdx.Expression.Or;
import spdx.Expression.Simple;
import spdx.Expression.With;
import spdx.ExpressionTools.mustParse;
import spdx.ExpressionTools.parse;
import spdx.License;
import spdx.expression.InvalidExpressionException;
import utest.Assert;
import utest.Test;

using spdx.ExpressionTools;

class ExpressionsParseTest extends Test {

    public function test__Simple_expressions_are_correctly_parsed() {
        Assert.same(Simple(Listed(License.MIT, false)), ExpressionTools.mustParse("MIT"));
        Assert.same(Simple(Listed(License.MIT, false)), ExpressionTools.parse("MIT"));
        Assert.same(Simple(Listed(License.ADSL, false)), ExpressionTools.parse("ADSL"));
        Assert.same(Simple(Listed(License.CDDL_1_0, true)), ExpressionTools.parse("CDDL-1.0+"));
        Assert.same(Simple(Custom(null, "23")), ExpressionTools.parse("LicenseRef-23"));
        Assert.same(
            Simple(Custom("spdx-tool-1.2", "MIT-Style-2")),
            ExpressionTools.parse("DocumentRef-spdx-tool-1.2:LicenseRef-MIT-Style-2")
        );
    }
    
    public function test__Invalid_simple_expressions_are_rejected() {
        Assert.isNull(ExpressionTools.parse(""));
        Assert.isNull(ExpressionTools.parse("67676767"));
        Assert.isNull(ExpressionTools.parse("Foobarbaz"));
        Assert.isNull(ExpressionTools.parse("LicenseRef-"));
        Assert.isNull(ExpressionTools.parse("LicenseRef-67+"));
        Assert.isNull(ExpressionTools.parse("cool-LicenseRef-foo"));
        Assert.isNull(ExpressionTools.parse("LicenseRef-foo:DocumentRef-bar"));
        Assert.isNull(ExpressionTools.parse("DocumentRef-ąęóść:LicenseRef-foo"));
        Assert.isNull(ExpressionTools.parse("DocumentRef-foo:LicenseRef-bar:MyRef-baz"));
        Assert.isNull(ExpressionTools.parse("LicenseRef-😎"));
    }
    
    public function test__Nested_parentheses_are_correctly_parsed() {
    
        final MIT = LicenseExpr.Listed(License.MIT, false);
        
        Assert.same(Simple(MIT), ExpressionTools.parse("(MIT)"));
        Assert.same(Simple(MIT), ExpressionTools.parse("((MIT))"));
        Assert.same(Simple(MIT), ExpressionTools.parse("(((MIT)))"));
        Assert.same(Simple(MIT), ExpressionTools.parse("((((MIT))))"));
        Assert.same(Simple(MIT), ExpressionTools.parse("(((((MIT)))))"));
        
        Assert.same(And(Simple(MIT), Simple(MIT)), ExpressionTools.parse("((MIT)) AND ((MIT))"));
        Assert.same(And(Simple(MIT), Simple(MIT)), ExpressionTools.parse("(((MIT)) AND ((MIT)))"));
    }
    
    public function test__Compound_expressions_are_correctly_parsed() {
        Assert.same(
            Or(
                Or(Simple(Listed(License.MIT, false)), Simple(Listed(License.APACHE_2_0, false))),
                Simple(Listed(License.GPL_2_0_ONLY, false))
            ),
            ExpressionTools.parse("MIT Or apache-2.0 or GPL-2.0-only")
        );
        Assert.same(
            And(
                Simple(Listed(License.MIT, false)),
                Or(
                    Simple(Listed(License.LGPL_2_1_OR_LATER, false)),
                    Simple(Listed(License.BSD_3_CLAUSE, false))
                )
            ),
            ExpressionTools.parse("MIT AND (LGPL-2.1-or-later OR BSD-3-Clause)")
        );
        Assert.same(
            Or(Simple(Listed(License.MIT, false)), Simple(Listed(License.ISC, false))),
            ExpressionTools.parse("(mit) or (isc)")
        );
        Assert.same(
            With(Listed(License.GPL_2_0_OR_LATER, false), Listed(Exception.AUTOCONF_2_0)),
            ExpressionTools.parse("GPL-2.0-or-later WITH Autoconf-exception-2.0")
        );
        Assert.same(
            With(Listed(License.GPL_2_0_OR_LATER, false), Custom(null, "custom")),
            ExpressionTools.parse("GPL-2.0-or-later WITH AdditionRef-custom")
        );
    }
    
    public function test__Invalid_compound_expressions_are_rejected() {
        Assert.isNull(ExpressionTools.parse(""));
        Assert.isNull(ExpressionTools.parse(" "));
        Assert.isNull(ExpressionTools.parse("(("));
        Assert.isNull(ExpressionTools.parse(")"));
        Assert.isNull(ExpressionTools.parse("()"));
        Assert.isNull(ExpressionTools.parse("+ + + +"));
        Assert.isNull(ExpressionTools.parse("AND"));
        Assert.isNull(ExpressionTools.parse("OR"));
        Assert.isNull(ExpressionTools.parse("WITH"));
        Assert.isNull(ExpressionTools.parse(" AND "));
        Assert.isNull(ExpressionTools.parse(" OR "));
        Assert.isNull(ExpressionTools.parse(" WITH "));
        Assert.isNull(ExpressionTools.parse("(AND)"));
        Assert.isNull(ExpressionTools.parse("(MIT)(MIT)"));
        Assert.isNull(ExpressionTools.parse("NONE+"));
        Assert.isNull(ExpressionTools.parse("NOASSERTION+"));
        Assert.isNull(ExpressionTools.parse("MIT MIT"));
        Assert.isNull(ExpressionTools.parse("MIT AND"));
        Assert.isNull(ExpressionTools.parse("MIT AND+"));
        Assert.isNull(ExpressionTools.parse("MIT AND BAR"));
        Assert.isNull(ExpressionTools.parse("MIT AND MIT MIT"));
        Assert.isNull(ExpressionTools.parse("MIT AND MIT (MIT)"));
        Assert.isNull(ExpressionTools.parse("MIT OR"));
        Assert.isNull(ExpressionTools.parse("MIT OR+"));
        Assert.isNull(ExpressionTools.parse("MIT OR BAR"));
        Assert.isNull(ExpressionTools.parse("MIT WITH"));
        Assert.isNull(ExpressionTools.parse("MIT WITH+"));
        Assert.isNull(ExpressionTools.parse("MIT WITH BAR"));
        Assert.isNull(ExpressionTools.parse("MIT WITH DocumentRef-👻:AdditionRef-yo"));
        Assert.isNull(ExpressionTools.parse("MIT WITH DocumentRef-foo:AdditionRef-bar:baz"));
        Assert.isNull(ExpressionTools.parse("MIT WITH DocumentRef-foo:xAdditionRef-bar"));
        Assert.isNull(ExpressionTools.parse("MIT WITH AdditionRef-foo:DocumentRef-bar"));
        Assert.isNull(ExpressionTools.parse("MIT WITH AdditionRef-"));
        Assert.isNull(ExpressionTools.parse("MIT WITH AdditionRef-привет"));
        Assert.isNull(ExpressionTools.parse("MIT WITH (AdditionRef-foo)"));
        Assert.isNull(ExpressionTools.parse("MIT WITH WITH "));
        Assert.isNull(ExpressionTools.parse("MIT WITH Swift-exception+"));
        Assert.isNull(ExpressionTools.parse("GPL-2.0-or-later WITH DocumentRef-custom"));
    }
    
    @:nullSafety(Off)
    public function test__Passing_null_as_an_argument_throws_an_exception() {
        Assert.exception(() -> parse(null), ArgumentException);
        Assert.exception(() -> mustParse(null), ArgumentException);
    }
    
    public function test__mustParse_throws_on_fail() {
        Assert.exception(() -> mustParse("tokenizer +"), InvalidExpressionException);
        Assert.exception(() -> mustParse("parser"), InvalidExpressionException);
    }
}
