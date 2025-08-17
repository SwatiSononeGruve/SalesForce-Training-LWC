public with sharing class AccountController {
    
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountsWithContacts() {
        return [
            SELECT Id, Name, Phone, Industry, BillingCity, BillingState
                , (SELECT Id, FirstName, LastName, Email, Phone FROM Contacts)
            FROM Account
            LIMIT 15
        ];
    }

    @AuraEnabled
    public static Account saveAccount(Account acc) {
        upsert acc;
        return acc;
    }
    @AuraEnabled(cacheable=true)
public static Map<String, Object> getRecordData(String objectApiName, Id recordId, List<String> fields) {
    if (String.isEmpty(objectApiName) || recordId == null || fields == null || fields.isEmpty()) {
        return null;
    }
    String soql = 'SELECT ' + String.join(fields, ',') + ' FROM ' + objectApiName + ' WHERE Id = :recordId LIMIT 1';
    SObject record = Database.query(soql);
    Map<String, Object> dataMap = new Map<String, Object>();
    for (String field : fields) {
        dataMap.put(field, record.get(field));
    }
    return dataMap;
}

 @AuraEnabled
    public static SObject upsertRecord(String objectApiName, Map<String, Object> fieldValues) {
        SObject sObj = (SObject) Type.forName('Schema.' + objectApiName).newInstance();
        for (String fieldName : fieldValues.keySet()) {
            sObj.put(fieldName, fieldValues.get(fieldName));
        }
        upsert sObj;
        return sObj;
    }

  
    @AuraEnabled
    public static void deleteAccount(Id accountId) {
        delete [SELECT Id FROM Account WHERE Id = :accountId];
    }

    @AuraEnabled
    public static Contact saveContact(Contact con) {
        upsert con;
        return con;
    }

    @AuraEnabled
    public static void deleteContact(Id contactId) {
        delete [SELECT Id FROM Contact WHERE Id = :contactId];
    }
}