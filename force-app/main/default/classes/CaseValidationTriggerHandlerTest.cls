@isTest
public class CaseValidationTriggerHandlerTest {

    /*
    @isTest
    static void testValidSerialNumber() {
        // Arrange: Create a valid Order with a Serial Number
        Order ord = new Order(
            Name = 'Test Order',
            Status = 'Draft',
            EffectiveDate = Date.today(),
            AccountId = createTestAccount().Id
        );
        insert ord;

        // Act: Create a Case of type Warranty Claim with a valid serial
        Case validCase = new Case(
            Type = 'Warranty Claim',
            Subject = 'Valid serial test',
            Serial_Number__c = ord.Serial_Number__c,
            Origin = 'Phone',
            Status = 'New'
        );

        Test.startTest();
        insert validCase;
        Test.stopTest();

        System.assertNotEquals(null, validCase.Id, 'Valid case should have been inserted successfully.');
    }

    @isTest
    static void testMissingSerialNumber() {
        // Act: Create a Case with missing serial number
        Case missingSerialCase = new Case(
            Type = 'Warranty Claim',
            Subject = 'Missing serial test',
            Origin = 'Email',
            Status = 'New'
        );

        Test.startTest();
        try {
            insert missingSerialCase;
            System.assert(false, 'Insert should have failed due to missing serial number');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Invalid or missing serial number'), 'Expected validation error');
        }
        Test.stopTest();
    }

    @isTest
    static void testInvalidSerialNumber() {
        // Act: Create a Case with a serial number not matching any Order
        Case invalidSerialCase = new Case(
            Type = 'Device Repair',
            Subject = 'Invalid serial test',
            Serial_Number__c = 'NON_EXISTENT_SERIAL',
            Origin = 'Web',
            Status = 'New'
        );

        Test.startTest();
        try {
            insert invalidSerialCase;
            System.assert(false, 'Insert should have failed due to invalid serial number');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Invalid or missing serial number'), 'Expected validation error');
        }
        Test.stopTest();
    }
    private static Account createTestAccount() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }*/
}