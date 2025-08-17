public class CaseValidationTriggerHandler {
  
    public static void validateSerialNumbers(List<Case> caseList) {
        for (Case c : caseList) {
            if ((c.Type == 'Warranty Claim' || c.Type == 'Device Repair') && 
                (c.Serial_Number__c == null || !isValidSerial(c.Serial_Number__c))) {
                c.addError('Invalid or missing serial number for warranty or repair case.');
            }
        }
    }

    private static Boolean isValidSerial(String serial) {
        // Query OrderItem (Order Product) instead of Order
        List<OrderItem> matchingItems = [
            SELECT Id 
            FROM OrderItem 
            WHERE Serial_Number__c = :serial 
            LIMIT 1
        ];
        return !matchingItems.isEmpty();
    }
}