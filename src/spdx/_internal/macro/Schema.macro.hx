// SPDX-License-Identifier: Zlib
package spdx._internal.macro;

/**
    A singular license or exception,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef Item = {
    reference: String,
    name: String,
    detailsUrl: String,
    referenceNumber: Int,
    isDeprecatedLicenseId: Bool,
    seeAlso: Array<String>,
}

/**
    A collection of licenses or exceptions,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef Collection = {

    /**
        Build identifier. Either a semantic version or a short hash.
    **/
    licenseListVersion: String,
    
    /**
        Build time, expressed as a ISO8601/RFC3339 datetime.
    **/
    releaseDate: String,
}

/**
    A singular license,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef License = {
    > Item,
    licenseId: String,
    isOsiApproved: Bool,
    ?isFsfLibre: Bool, // see <https://github.com/spdx/LicenseListPublisher/issues/221>
}

/**
    A collection of licenses,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef LicenseData = {
    > Collection,
    licenses: Array<License>,
}

/**
    A singular exception,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef Exception = {
    > Item,
    licenseExceptionId: String,
}

/**
    A collection of exceptions,
    as seen ine JSON output format of the SPDX license list data.
**/
typedef ExceptionData = {
    > Collection,
    exceptions: Array<Exception>,
}
