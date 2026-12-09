// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx._internal.Tokenizer.Token;
import spdx._internal.Tokenizer.TokenizeResult.Err;
import spdx._internal.Tokenizer.TokenizeResult.Ok;
import spdx._internal.Tokenizer.tokenize;
import utest.Assert;
import utest.Test;

using spdx.ExpressionTools;

class TokenizerTest extends Test {

    public function test__Tokenizer_can_tokenize_an_empty_string() {
        Assert.same(Ok([]), tokenize(""));
        Assert.same(Ok([]), tokenize(" "));
        Assert.same(Ok([]), tokenize("             "));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier() {
        Assert.same(Ok([Token.Identifier("o")]), tokenize("o"));
        Assert.same(Ok([Token.Identifier("AbC")]), tokenize("AbC"));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenize("MIT"));
        Assert.same(Ok([Token.Identifier("NONE")]), tokenize("NONE"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier_surrounded_with_whitespace() {
        Assert.same(Ok([Token.Identifier("MIT")]), tokenize("MIT   "));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenize("   MIT"));
        Assert.same(Ok([Token.Identifier("MIT")]), tokenize("   MIT   "));
    }
    
    public function test__Tokenizer_can_tokenize_multiple_identifiers() {
        Assert.same(Ok([Token.Identifier("AB"), Token.Identifier("AB")]), tokenize("AB AB"));
        Assert.same(Ok([Token.Identifier("AB"), Token.Identifier("CD")]), tokenize("AB CD"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_operator() {
        Assert.same(Ok([Token.OpenParen]), tokenize("("));
        Assert.same(Ok([Token.CloseParen]), tokenize(")"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenize("+"));
        Assert.same(Ok([Token.OpAnd]), tokenize("and"));
        Assert.same(Ok([Token.OpAnd]), tokenize("AND"));
        Assert.same(Ok([Token.OpAnd]), tokenize("AnD"));
        Assert.same(Ok([Token.OpOr]), tokenize("or"));
        Assert.same(Ok([Token.OpOr]), tokenize("OR"));
        Assert.same(Ok([Token.OpOr]), tokenize("oR"));
        Assert.same(Ok([Token.OpWith]), tokenize("with"));
        Assert.same(Ok([Token.OpWith]), tokenize("WITH"));
        Assert.same(Ok([Token.OpWith]), tokenize("wITh"));
    }
    
    public function test__Tokenizer_recognizes_parentheses_without_whitespace() {
        Assert.same(Ok([Token.OpenParen, Token.CloseParen]), tokenize("()"));
        Assert.same(Ok([Token.OpenParen, Token.OpenParen]), tokenize("(("));
        Assert.same(Ok([Token.Identifier("A"), Token.CloseParen]), tokenize("A)"));
        Assert.same(Ok([Token.Identifier("A"), Token.OpenParen]), tokenize("A("));
        Assert.same(Ok([
            Token.OpenParen,
            Token.Identifier("A"),
            Token.CloseParen
        ]), tokenize("(A)"));
    }
    
    public function test__Tokenizer_recognizes_plus_operator_only_after_an_identifier() {
        Assert.same(Ok([Token.Identifier("A"), Token.OpPlus]), tokenize("A+"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenize("or+"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenize("++"));
        Assert.same(Err(UnexpectedOperatorPlus), tokenize(" +"));
    }
}
