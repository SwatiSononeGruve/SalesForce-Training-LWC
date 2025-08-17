@isTest
public class GovernorLimit_Test {

    @testSetup
    static void setupData() {
        // Create 200 accounts, each with 2 contacts
        GovernorLimit.createTestData(200, 2);
    }

    /* ===== 1. SOQL ===== 
    @isTest static void testSOQLBad() {
        Test.startTest();
        try {
            GovernorLimit.soqlBad();
        } catch (Exception e) {
            System.debug('Expected SOQL limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testSOQLGood() {
        Test.startTest();
        GovernorLimit.soqlGood();
        Test.stopTest();
    }
*/
    /* ===== 2. DML ===== 
    @isTest static void testDMLBad() {
        Test.startTest();
        try {
            GovernorLimit.dmlBad();
        } catch (Exception e) {
            System.debug('Expected DML limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testDMLGood() {
        Test.startTest();
        GovernorLimit.dmlGood();
        Test.stopTest();
    }
*/
    /* ===== 3. Heap ===== 
    @isTest static void testHeapBad() {
        Test.startTest();
        try {
            GovernorLimit.heapBad();
        } catch (Exception e) {
            System.debug('Expected Heap limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testHeapGood() {
        Test.startTest();
        GovernorLimit.heapGood();
        Test.stopTest();
    }
*/
    /* ===== 4. CPU Time ===== 
    @isTest static void testCPUBad() {
        Test.startTest();
        try {
            GovernorLimit.cpuBad();
        } catch (Exception e) {
            System.debug('Expected CPU limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testCPUGood() {
        Test.startTest();
        GovernorLimit.cpuGood();
        Test.stopTest();
    }
*/
    /* ===== 5. Callouts ===== 
    @isTest static void testCalloutsBad() {
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new FeedbackCalloutMock());
    try {
        GovernorLimit.calloutsBad();
    } catch (Exception e) {
        System.debug('Expected Callout limit exception: ' + e.getMessage());
    }
    Test.stopTest();
}

@isTest static void testCalloutsGood() {
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new FeedbackCalloutMock());
    GovernorLimit.calloutsGood();
    Test.stopTest();
}

*/
    /* ===== 6. Email ===== 
    @isTest static void testEmailBad() {
        Test.startTest();
        try {
            GovernorLimit.emailBad();
        } catch (Exception e) {
            System.debug('Expected Email limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testEmailGood() {
        Test.startTest();
        GovernorLimit.emailGood();
        Test.stopTest();
    }
*/
    /* ===== 7. Future ===== 
    @isTest static void testFutureBad() {
        Test.startTest();
        try {
            GovernorLimit.futureBad();
        } catch (Exception e) {
            System.debug('Expected Future call limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testFutureGood() {
        Test.startTest();
        GovernorLimit.futureGood();
        Test.stopTest();
    }
*/
    /* ===== 8. Queueable =====
    @isTest static void testQueueableBad() {
        Test.startTest();
        try {
            GovernorLimit.queueableBad();
        } catch (Exception e) {
            System.debug('Expected Queueable limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testQueueableGood() {
        Test.startTest();
        GovernorLimit.queueableGood();
        Test.stopTest();
    }
 */
    /* ===== 9. QueryLocator Limit ===== 
    @isTest static void testQueryLocatorLimit() {
        Test.startTest();
        try {
            Database.getQueryLocator('SELECT Id FROM Contact LIMIT 10001');
        } catch (Exception e) {
            System.debug('Expected QueryLocator limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }
*/
    /*
    @isTest static void testQueueableLocatorBad() {
        Test.startTest();
        try {
            GovernorLimit.queryLocatorGood();
        } catch (Exception e) {
            System.debug('Expected Queueable limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest static void testQueueableLocatorGood() {
        Test.startTest();
        GovernorLimit.queueableBad();
        Test.stopTest();
    }
*/
    /* ===== 10. Show Limits ===== */
    @isTest static void testShowLimits() {
        Test.startTest();
        GovernorLimit.showLimits();
        Test.stopTest();
    }
}