// Handler Class: OpportunityTriggerHandler
public class OpportunityTriggerHandler {
    public static void handleAfterUpdate(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        List<Order> ordersToInsert = new List<Order>();
        List<Product2> productsToUpdate = new List<Product2>();

        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap.get(opp.Id);
            if (opp.StageName == 'Closed Won' && oldOpp.StageName != 'Closed Won') {
                Order ord = new Order(
                    AccountId = opp.AccountId,
                    OpportunityId = opp.Id,
                    Status = 'Draft',
                    EffectiveDate = Date.today()
                );
                ordersToInsert.add(ord);
                
                // Send Order Confirmation Email (asynchronously)
                Contact contact = [SELECT Id, Email FROM Contact WHERE AccountId = :opp.AccountId LIMIT 1];
                if (contact.Email != null) {
                    System.debug(' XXX --- contact.Email --- '+contact.Email);
                    OrderEmailNotification.sendOrderConfirmation(contact.Email, opp.Name);
                }

                if (opp.ProductCode__c != null) {
                    List<Product2> prods = [SELECT Id, Stock__c FROM Product2 WHERE Id = :opp.ProductCode__c LIMIT 1];
                    if (!prods.isEmpty()) {
                        Product2 prod = prods[0];
                        prod.Stock__c = prod.Stock__c != null ? prod.Stock__c - opp.TotalOpportunityQuantity : 0;
                        productsToUpdate.add(prod);
                    }
                }
            }
        }
        

        if (!ordersToInsert.isEmpty()) insert ordersToInsert;
        if (!productsToUpdate.isEmpty()) update productsToUpdate;
    }
}