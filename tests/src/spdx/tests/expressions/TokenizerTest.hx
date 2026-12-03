// SPDX-License-Identifier: Zlib
package spdx.tests.expressions;

import spdx.expression.Tokenizer.Token;
import spdx.expression.Tokenizer.tokenizeExpr;
import utest.Assert;
import utest.Test;

using spdx.ExpressionTools;

class TokenizerTest extends Test {

    public function test__Tokenizer_can_tokenize_an_empty_string() {
        Assert.same([], tokenizeExpr(""));
        Assert.same([], tokenizeExpr(" "));
        Assert.same([], tokenizeExpr("             "));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier() {
        Assert.same([Token.Identifier("o")], tokenizeExpr("o"));
        Assert.same([Token.Identifier("AbC")], tokenizeExpr("AbC"));
        Assert.same([Token.Identifier("MIT")], tokenizeExpr("MIT"));
        Assert.same([Token.Identifier("NONE")], tokenizeExpr("NONE"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_identifier_surrounded_with_whitespace() {
        Assert.same([Token.Identifier("MIT")], tokenizeExpr("MIT   "));
        Assert.same([Token.Identifier("MIT")], tokenizeExpr("   MIT"));
        Assert.same([Token.Identifier("MIT")], tokenizeExpr("   MIT   "));
    }
    
    public function test__Tokenizer_can_tokenize_multiple_identifiers() {
        Assert.same([Token.Identifier("ABC"), Token.Identifier("ABC")], tokenizeExpr("ABC ABC"));
        Assert.same([Token.Identifier("ABC"), Token.Identifier("DEF")], tokenizeExpr("ABC DEF"));
    }
    
    public function test__Tokenizer_can_tokenize_a_single_operator() {
        Assert.same([Token.OpenParen], tokenizeExpr("("));
        Assert.same([Token.CloseParen], tokenizeExpr(")"));
        Assert.same([Token.OpPlus], tokenizeExpr("+"));
        Assert.same([Token.OpAnd], tokenizeExpr("and"));
        Assert.same([Token.OpAnd], tokenizeExpr("AND"));
        Assert.same([Token.OpAnd], tokenizeExpr("AnD"));
        Assert.same([Token.OpOr], tokenizeExpr("or"));
        Assert.same([Token.OpOr], tokenizeExpr("OR"));
        Assert.same([Token.OpOr], tokenizeExpr("oR"));
        Assert.same([Token.OpWith], tokenizeExpr("with"));
        Assert.same([Token.OpWith], tokenizeExpr("WITH"));
        Assert.same([Token.OpWith], tokenizeExpr("wITh"));
    }
    
    public function test__Tokenizer_recognizes_parentheses_without_whitespace() {
        Assert.same([Token.OpenParen, Token.CloseParen], tokenizeExpr("()"));
        Assert.same([Token.OpenParen, Token.OpenParen], tokenizeExpr("(("));
        Assert.same([Token.Identifier("A"), Token.CloseParen], tokenizeExpr("A)"));
        Assert.same([Token.Identifier("A"), Token.OpenParen], tokenizeExpr("A("));
        Assert.same([
            Token.OpenParen,
            Token.Identifier("A"),
            Token.CloseParen
        ], tokenizeExpr("(A)"));
    }
    
    public function test__Tokenizer_recognizes_plus_operator() {
        Assert.same([Token.OpPlus, Token.OpPlus], tokenizeExpr("++"));
        Assert.same([Token.Identifier("A"), Token.OpPlus], tokenizeExpr("A+"));
        Assert.same([Token.OpOr, Token.OpPlus, Token.OpOr], tokenizeExpr("or+or"));
    }
}
