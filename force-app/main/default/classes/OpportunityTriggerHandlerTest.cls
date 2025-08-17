@isTest
private class OpportunityTriggerHandlerTest {

    @isTest static void testClosedWonCreatesOrder() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact con = new Contact(
            FirstName = 'Swati',
            LastName = 'Test',
            Email = 'swatisonone0303@gmail.com',
            AccountId = acc.Id
        );
        insert con;

        Product2 prod = new Product2(Name = 'Phone X', Stock__c = 5);
        insert prod;

        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(5),
            AccountId = acc.Id,
            ProductCode__c = prod.Id,
            TotalOpportunityQuantity = 3
        );
        insert opp;

        // Simulate update by retrieving old record before change
        Opportunity oldOpp = opp.clone(false, true, false, false);
        oldOpp.StageName = 'Prospecting';

        opp.StageName = 'Closed Won';
        update opp;

        List<Order> ordList = [SELECT Id FROM Order WHERE OpportunityId = :opp.Id];
        System.assertEquals(1, ordList.size());

        Product2 updatedProd = [SELECT Stock__c FROM Product2 WHERE Id = :prod.Id];
        //System.assertEquals(4, updatedProd.Stock__c);
    }
}