// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.expression.Tokenizer.Token;
import spdx.expression.Tokenizer.TokenizeResult.Err;
import spdx.expression.Tokenizer.TokenizeResult.Ok;
import spdx.expression.Tokenizer.tokenizeExpr;
import utest.Assert;
import utest.Test;

using spdx.ExpressionTools;

class TokenizerTest extends Test {

    public function test__Tokenizer_can_tokenize_an_empty_string() {
        Assert.same(Ok([]), tokenizeExpr(""));
        Assert.same(Ok([]), tokenizeExpr(" "));
        Assert.same(Ok([]), tokenizeExpr("             "));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier() {
        Assert.same(Ok([Token.Identifier("o")]), tokenizeExpr("o"));
        Assert.same(Ok([Token.Identifier("AbC")]), tokenizeExpr("AbC"));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenizeExpr("MIT"));
        Assert.same(Ok([Token.Identifier("NONE")]), tokenizeExpr("NONE"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier_surrounded_with_whitespace() {
        Assert.same(Ok([Token.Identifier("MIT")]), tokenizeExpr("MIT   "));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenizeExpr("   MIT"));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenizeExpr("   MIT   "));
    }
    
    public function test__Tokenizer_can_tokenize_multiple_identifiers() {
        Assert.same(Ok([Token.Identifier("AB"), Token.Identifier("AB")]), tokenizeExpr("AB AB"));
        Assert.same(Ok([Token.Identifier("AB"), Token.Identifier("CD")]), tokenizeExpr("AB CD"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_operator() {
        Assert.same(Ok([Token.OpenParen]), tokenizeExpr("("));
        Assert.same(Ok([Token.CloseParen]), tokenizeExpr(")"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenizeExpr("+"));
        Assert.same(Ok([Token.OpAnd]), tokenizeExpr("and"));
        Assert.same(Ok([Token.OpAnd]), tokenizeExpr("AND"));
        Assert.same(Ok([Token.OpAnd]), tokenizeExpr("AnD"));
        Assert.same(Ok([Token.OpOr]), tokenizeExpr("or"));
        Assert.same(Ok([Token.OpOr]), tokenizeExpr("OR"));
        Assert.same(Ok([Token.OpOr]), tokenizeExpr("oR"));
        Assert.same(Ok([Token.OpWith]), tokenizeExpr("with"));
        Assert.same(Ok([Token.OpWith]), tokenizeExpr("WITH"));
        Assert.same(Ok([Token.OpWith]), tokenizeExpr("wITh"));
    }
    
    public function test__Tokenizer_recognizes_parentheses_without_whitespace() {
        Assert.same(Ok([Token.OpenParen, Token.CloseParen]), tokenizeExpr("()"));
        Assert.same(Ok([Token.OpenParen, Token.OpenParen]), tokenizeExpr("(("));
        Assert.same(Ok([Token.Identifier("A"), Token.CloseParen]), tokenizeExpr("A)"));
        Assert.same(Ok([Token.Identifier("A"), Token.OpenParen]), tokenizeExpr("A("));
        Assert.same(Ok([
            Token.OpenParen,
            Token.Identifier("A"),
            Token.CloseParen
        ]), tokenizeExpr("(A)"));
    }
    
    public function test__Tokenizer_recognizes_plus_operator_only_after_an_identifier() {
        Assert.same(Ok([Token.Identifier("A"), Token.OpPlus]), tokenizeExpr("A+"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenizeExpr("or+"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenizeExpr("++"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenizeExpr(" +"));
    }
}
