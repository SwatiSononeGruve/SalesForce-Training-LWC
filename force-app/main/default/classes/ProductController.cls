public with sharing class ProductController {

    @AuraEnabled(cacheable=true)
    public static List<Product2> getProducts() {
        return [SELECT Id, Name, Description, Family, ProductCode, IsActive, (SELECT UnitPrice FROM PricebookEntries WHERE IsActive = TRUE AND Pricebook2.IsStandard = TRUE LIMIT 1)
                FROM Product2
                WHERE Family = 'Mobile' AND IsActive = TRUE];
    }
    @AuraEnabled
    public static void addProductToOpportunity(Id opportunityId, Id productId) {
        Opportunity opp = [SELECT Id, Pricebook2Id FROM Opportunity WHERE Id = :opportunityId LIMIT 1];
        if (opp.Pricebook2Id == null) {
            opp.Pricebook2Id = [SELECT Id FROM Pricebook2 WHERE IsStandard = TRUE LIMIT 1].Id;
            update opp;
        }
        
        /*PricebookEntry entry = [SELECT Id, UnitPrice 
                                FROM PricebookEntry 
                                WHERE Product2Id = :productId 
                                AND IsActive = TRUE 
                                AND Pricebook2Id = :opp.Pricebook2Id
                                LIMIT 1];
*/
        List<PricebookEntry> entries = [
                SELECT Id, UnitPrice 
                FROM PricebookEntry 
                WHERE Product2Id = :productId 
                AND IsActive = TRUE
                AND Pricebook2Id = :opp.Pricebook2Id
                LIMIT 1
            ];
            
            if (entries.isEmpty()) {
                throw new AuraHandledException('No active PricebookEntry found for the selected product.');
            }

PricebookEntry entry = entries[0];

     
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opportunityId,
            PricebookEntryId = entry.Id,
            Quantity = 1,
            UnitPrice = entry.UnitPrice
        );
        insert oli;
        
        
    }
    
    // 3. Get low stock products (Optional feature)
    @AuraEnabled(cacheable=true)
    public static List<Product2> getLowStockProducts() {
        return [
            SELECT Id, Name, Stock__c 
            FROM Product2 
            WHERE Stock__c < 10 AND Family = 'Mobile'
        ];
    }
}