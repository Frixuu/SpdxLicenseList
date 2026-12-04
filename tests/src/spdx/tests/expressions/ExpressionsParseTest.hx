// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import haxe.exceptions.ArgumentException;
import spdx.Exception;
import spdx.Expression.And;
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

    private static final MIT: Expression = Simple(Listed(License.MIT, false));
    
    public function test__Simple_expressions_are_correctly_parsed() {
        Assert.same(MIT, mustParse("MIT"));
        Assert.same(MIT, parse("MIT"));
        Assert.same(Simple(Listed(License.ADSL, false)), parse("ADSL"));
        Assert.same(Simple(Listed(License.CDDL_1_0, true)), parse("CDDL-1.0+"));
        Assert.same(Simple(Custom(null, "23")), parse("LicenseRef-23"));
        Assert.same(
            Simple(Custom("spdx-tool-1.2", "MIT-Style-2")),
            parse("DocumentRef-spdx-tool-1.2:LicenseRef-MIT-Style-2")
        );
    }
    
    public function test__Invalid_simple_expressions_are_rejected() {
        Assert.isNull(parse(""));
        Assert.isNull(parse("67676767"));
        Assert.isNull(parse("Foobarbaz"));
        Assert.isNull(parse("LicenseRef-"));
        Assert.isNull(parse("LicenseRef-67+"));
        Assert.isNull(parse("cool-LicenseRef-foo"));
        Assert.isNull(parse("LicenseRef-foo:DocumentRef-bar"));
        Assert.isNull(parse("DocumentRef-ąęóść:LicenseRef-foo"));
        Assert.isNull(parse("DocumentRef-foo:LicenseRef-bar:MyRef-baz"));
        Assert.isNull(parse("LicenseRef-😎"));
    }
    
    public function test__Nested_parentheses_are_correctly_parsed() {
    
        Assert.same(MIT, parse("(MIT)"));
        Assert.same(MIT, parse("((MIT))"));
        Assert.same(MIT, parse("(((MIT)))"));
        Assert.same(MIT, parse("((((MIT))))"));
        Assert.same(MIT, parse("(((((MIT)))))"));
        
        Assert.same(And(MIT, MIT), parse("((MIT)) AND ((MIT))"));
        Assert.same(And(MIT, MIT), parse("(((MIT)) AND ((MIT)))"));
    }
    
    public function test__Compound_expressions_are_correctly_parsed() {
        Assert.same(
            Or(
                Or(MIT, Simple(Listed(License.APACHE_2_0, false))),
                Simple(Listed(License.GPL_2_0_ONLY, false))
            ),
            parse("MIT Or apache-2.0 or GPL-2.0-only")
        );
        Assert.same(
            And(
                MIT,
                Or(
                    Simple(Listed(License.LGPL_2_1_OR_LATER, false)),
                    Simple(Listed(License.BSD_3_CLAUSE, false))
                )
            ),
            parse("MIT AND (LGPL-2.1-or-later OR BSD-3-Clause)")
        );
        Assert.same(Or(MIT, Simple(Listed(License.ISC, false))), parse("(mit) or (isc)"));
        Assert.same(
            With(Listed(License.GPL_2_0_OR_LATER, false), Listed(Exception.AUTOCONF_2_0)),
            parse("GPL-2.0-or-later WITH Autoconf-exception-2.0")
        );
        Assert.same(
            With(Listed(License.GPL_2_0_OR_LATER, false), Custom(null, "custom")),
            parse("GPL-2.0-or-later WITH AdditionRef-custom")
        );
    }
    
    public function test__Invalid_compound_expressions_are_rejected() {
        Assert.isNull(parse(""));
        Assert.isNull(parse(" "));
        Assert.isNull(parse("(("));
        Assert.isNull(parse(")"));
        Assert.isNull(parse("()"));
        Assert.isNull(parse("+ + + +"));
        Assert.isNull(parse("AND"));
        Assert.isNull(parse("OR"));
        Assert.isNull(parse("WITH"));
        Assert.isNull(parse(" AND "));
        Assert.isNull(parse(" OR "));
        Assert.isNull(parse(" WITH "));
        Assert.isNull(parse("(AND)"));
        Assert.isNull(parse("(MIT)(MIT)"));
        Assert.isNull(parse("NONE+"));
        Assert.isNull(parse("NOASSERTION+"));
        Assert.isNull(parse("MIT MIT"));
        Assert.isNull(parse("MIT AND"));
        Assert.isNull(parse("MIT AND+"));
        Assert.isNull(parse("MIT AND BAR"));
        Assert.isNull(parse("MIT AND MIT MIT"));
        Assert.isNull(parse("MIT AND MIT (MIT)"));
        Assert.isNull(parse("MIT OR"));
        Assert.isNull(parse("MIT OR+"));
        Assert.isNull(parse("MIT OR BAR"));
        Assert.isNull(parse("MIT WITH"));
        Assert.isNull(parse("MIT WITH+"));
        Assert.isNull(parse("MIT WITH BAR"));
        Assert.isNull(parse("MIT WITH DocumentRef-👻:AdditionRef-yo"));
        Assert.isNull(parse("MIT WITH DocumentRef-foo:AdditionRef-bar:baz"));
        Assert.isNull(parse("MIT WITH DocumentRef-foo:xAdditionRef-bar"));
        Assert.isNull(parse("MIT WITH AdditionRef-foo:DocumentRef-bar"));
        Assert.isNull(parse("MIT WITH AdditionRef-"));
        Assert.isNull(parse("MIT WITH AdditionRef-привет"));
        Assert.isNull(parse("MIT WITH (AdditionRef-foo)"));
        Assert.isNull(parse("MIT WITH WITH "));
        Assert.isNull(parse("MIT WITH Swift-exception+"));
        Assert.isNull(parse("GPL-2.0-or-later WITH DocumentRef-custom"));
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
