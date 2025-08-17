@isTest
private class ProductControllerTest {

    @testSetup
    static void setupData() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Standard Pricebook if not present
        Pricebook2 stdPb = [SELECT Id FROM Pricebook2 WHERE IsStandard = TRUE LIMIT 1];

        // Create Product
        Product2 prod = new Product2(Name = 'Test Mobile', IsActive = TRUE, Family = 'Mobile');
        insert prod;

        // Create PricebookEntry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = stdPb.Id,
            Product2Id = prod.Id,
            UnitPrice = 1000,
            IsActive = TRUE,
            UseStandardPrice = FALSE
        );
        insert pbe;

        // Create Opportunity
        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10)
        );
        insert opp;
    }

    @isTest
    static void testAddProductToOpportunity() {
        // Fetch required records
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Product2 prod = [SELECT Id FROM Product2 LIMIT 1];

        // Call the method
        Test.startTest();
        ProductController.addProductToOpportunity(opp.Id, prod.Id);
        Test.stopTest();

        // Verify OpportunityLineItem created
        List<OpportunityLineItem> olis = [
            SELECT Id, OpportunityId, PricebookEntryId, Quantity, UnitPrice
            FROM OpportunityLineItem
            WHERE OpportunityId = :opp.Id
        ];
        System.assertEquals(1, olis.size(), 'One OpportunityLineItem should be created');

        // Verify Order created
        List<Order> orders = [
            SELECT Id FROM Order WHERE OpportunityId = :opp.Id
        ];
        System.assertEquals(1, orders.size(), 'One Order should be created');

        // Verify OrderItem created
        List<OrderItem> orderItems = [
            SELECT Id FROM OrderItem WHERE OrderId = :orders[0].Id
        ];
        System.assertEquals(1, orderItems.size(), 'One OrderItem should be created');
    }
}