// SPDX-License-Identifier: Zlib
package spdx.tests.licenses;

import spdx.License;
import spdx.NullArgumentException;
import utest.Assert;
import utest.Test;

class LicensesInvalidTest extends Test {

    public function test__Lookup_of_invalid_license_IDs_returns_null() {
        Assert.isNull(License.getById(""));
        Assert.isNull(License.getById(" "));
        Assert.isNull(License.getById("INVALID-ID"));
        Assert.isNull(License.getById("Apache License 2.0")); // a name
        Assert.isNull(License.getById("NONE"));
        Assert.isNull(License.getById("NOASSERTION"));
        Assert.isNull(License.getById("(OFL-1.0)")); // an expression
    }
    
    public function test__Lookup_of_invalid_license_names_returns_null() {
        Assert.isNull(License.getByName(""));
        Assert.isNull(License.getByName(" "));
        Assert.isNull(License.getByName("An invalid name"));
        Assert.isNull(License.getByName("Apache-2.0")); // an ID
        Assert.isNull(License.getByName("NONE"));
        Assert.isNull(License.getByName("NOASSERTION"));
    }
    
    @:nullSafety(Off)
    public function test__Lookup_of_null_throws_an_exception() {
        Assert.exception(() -> License.getById(null), NullArgumentException);
        Assert.exception(() -> License.getByName(null), NullArgumentException);
    }
}
