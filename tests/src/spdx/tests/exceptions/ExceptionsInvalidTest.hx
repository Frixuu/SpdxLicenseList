// SPDX-License-Identifier: Zlib
package spdx.tests.exceptions;

import spdx.NullArgumentException;
import utest.Assert;
import utest.Test;

class ExceptionsInvalidTest extends Test {

    public function test__Lookup_of_invalid_exception_IDs_returns_null() {
        Assert.isNull(Exception.getById(""));
        Assert.isNull(Exception.getById(" "));
        Assert.isNull(Exception.getById("INVALID-ID"));
        Assert.isNull(Exception.getById("Romic Exception")); // a name
        Assert.isNull(Exception.getById("NONE"));
        Assert.isNull(Exception.getById("NOASSERTION"));
        Assert.isNull(Exception.getById("(eCos-exception-2.0)")); // an expression
        Assert.isNull(Exception.getById("MIT WITH eCos-exception-2.0")); // an expression
    }
    
    public function test__Lookup_of_invalid_exception_names_returns_null() {
        Assert.isNull(Exception.getByName(""));
        Assert.isNull(Exception.getByName(" "));
        Assert.isNull(Exception.getByName("An invalid name"));
        Assert.isNull(Exception.getByName("GCC-exception-2.0")); // an ID
        Assert.isNull(Exception.getByName("NONE"));
        Assert.isNull(Exception.getByName("NOASSERTION"));
    }
    
    @:nullSafety(Off)
    public function test__Lookup_of_null_throws_an_exception() {
        Assert.exception(() -> Exception.getById(null), NullArgumentException);
        Assert.exception(() -> Exception.getByName(null), NullArgumentException);
    }
}
