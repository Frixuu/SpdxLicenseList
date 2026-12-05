// SPDX-License-Identifier: Zlib
package spdx.tests;

import spdx.tests.exceptions.ExceptionsInvalidTest;
import spdx.tests.exceptions.NokiaQtExceptionTest;
import spdx.tests.expressions.ExpressionsAndTest;
import spdx.tests.expressions.ExpressionsOrTest;
import spdx.tests.expressions.ExpressionsParseTest;
import spdx.tests.expressions.ExpressionsPlusTest;
import spdx.tests.expressions.ExpressionsStringifyTest;
import spdx.tests.expressions.ExpressionsWithTest;
import spdx.tests.expressions.TokenizerTest;
import spdx.tests.licenses.LicensesInvalidTest;
import spdx.tests.licenses.MitTest;
import utest.Runner;
import utest.ui.Report;

final class TestSuiteMain {

    private static function main() {
    
        final runner = new Runner();
        
        #if instrument
        runner.onComplete.add(_ -> {
            instrument.coverage.Coverage.endCoverage();
        });
        #end
        
        runner.addCase(new ExceptionsInvalidTest());
        runner.addCase(new ExpressionsParseTest());
        runner.addCase(new ExpressionsStringifyTest());
        runner.addCase(new ExpressionsAndTest());
        runner.addCase(new ExpressionsOrTest());
        runner.addCase(new ExpressionsPlusTest());
        runner.addCase(new ExpressionsWithTest());
        runner.addCase(new LicensesInvalidTest());
        runner.addCase(new MitTest());
        runner.addCase(new NokiaQtExceptionTest());
        runner.addCase(new TokenizerTest());
        
        Report.create(runner);
        runner.run();
    }
}
