public class ContactUpdateTriggerHandler {
    public static void UpdateContactCount(List<Contact> conList, List<Contact> oldList) {
        Set<Id> accounts = new Set<Id>();
        
        for (Contact c : conList) {
            if (c.AccountId != null) {
                accounts.add(c.AccountId);
            }
        }

        if (oldList != null) {
            for (Contact c : oldList) {
                if (c.AccountId != null) {
                    accounts.add(c.AccountId);
                }
            }
        }

        Map<Id, Integer> contactmap = new Map<Id, Integer>();

        List<Account> acc = [
            SELECT Id, (SELECT Id FROM Contacts)
            FROM Account
            WHERE Id IN :accounts
        ];

        for (Account a : acc) {
            Integer count = (a.Contacts != null) ? a.Contacts.size() : 0;
            contactmap.put(a.Id, count);
        }
        System.debug(contactmap);
        List<Account> updateAccounts = new List<Account>();
        for (Id accountId : contactmap.keySet()) {
            updateAccounts.add(new Account(Id = accountId, No_Of_Contact__c = contactmap.get(accountId)));
        }
        System.debug(updateAccounts);
        if (!updateAccounts.isEmpty()) {
            update updateAccounts;
        }
    }
}