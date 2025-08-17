@isTest
public class GovernorLimitSosl_Test {
    @testSetup
    static void setup_Data() {
        GovernorLimit_sosl.createAccountsForSOSL(2100);
    }
    /*
    static testMethod void testSOSLBad() {
        Test.startTest();
        GovernorLimit_sosl.soslBad();
        Test.stopTest();
    }
    static testMethod void testSOSLGood() {
        Test.startTest();
        GovernorLimit_sosl.soslGood();
        Test.stopTest();
    }*/

    static testMethod void testSOSLRecordLimitBad() {
        Test.startTest();
        try {
            GovernorLimit_sosl.soslRecordLimitBad();
        } catch (Exception e) {
            System.debug('Expected record limit exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    static testMethod void testSOSLRecordLimitGood() {
        Test.startTest();
        GovernorLimit_sosl.soslRecordLimitGood();
        Test.stopTest();
    }
}