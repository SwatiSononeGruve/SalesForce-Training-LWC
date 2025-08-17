public class GovernorLimit {

    /* ========= Utility: Create Dummy Data ========= */
    public static void createTestData(Integer numAccounts, Integer contactsPerAccount) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < numAccounts; i++) {
            accounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert accounts;

        List<Contact> contacts = new List<Contact>();
        for (Account acc : accounts) {
            for (Integer j = 0; j < contactsPerAccount; j++) {
                contacts.add(new Contact(LastName = 'Contact ' + j, AccountId = acc.Id));
            }
        }
        insert contacts;
    }

    /* ========= 1. SOQL Query Limit ========= */
    public static void soqlBad() {
        List<Account> accs = [SELECT Id FROM Account LIMIT 150];
        for (Account acc : accs) {
            List<Contact> c = [SELECT Id FROM Contact WHERE AccountId = :acc.Id LIMIT 1];
        }
    }
    public static void soqlGood() {
        List<Account> accList = [SELECT Id FROM Account LIMIT 150];
        Set<Id> accIds = new Set<Id>();
        for (Account acc : accList) accIds.add(acc.Id);
        Map<Id, Contact> contactMap = new Map<Id, Contact>(
            [SELECT Id, AccountId FROM Contact WHERE AccountId IN :accIds]
        );
        System.debug('Contacts retrieved: ' + contactMap.size());
    }

    /* ========= 2. DML Statement Limit ========= */
    public static void dmlBad() {
        List<Account> accList = [SELECT Id FROM Account LIMIT 200];
        for (Account acc : accList) {
            acc.Name = 'Bad Update';
            update acc; 
        }
    }
    public static void dmlGood() {
        List<Account> accList = [SELECT Id FROM Account LIMIT 200];
        for (Account acc : accList) acc.Name = 'Good Update';
        update accList;
    }

    /* ========= 3. Heap Size Limit ========= */
    public static void heapBad() {
        String str = '';
        for (Integer i = 0; i < 10000000; i++) {
            str += 'x'; 
        }
        System.debug(str.length());
    }
    public static void heapGood() {
        List<String> sb = new List<String>();
        for (Integer i = 0; i < 10000000; i++) {
            sb.add('x');
        }
        System.debug(sb.toString().length());
    }

    /* ========= 4. CPU Time Limit ========= */
    public static void cpuBad() {
        Integer count = 0;
        for (Integer i = 0; i < 10000000; i++) count++;
        System.debug(count);
    }
    public static void cpuGood() {
        Integer count = 10000000;
        System.debug(count);
    }

    /* ===== 8. Callouts ===== */
    public static void calloutsBad() {
        for (Integer i = 0; i < 101; i++) {
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:FeedBackApi/services/apexrest/FeedbackReceiver');
            req.setMethod('GET');
            h.send(req);
        }
    }
    
    public static void calloutsGood() {
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:FeedBackApi/services/apexrest/FeedbackReceiver');
        req.setMethod('GET');
        HttpResponse res = h.send(req);
        System.debug(res.getStatus());
    }

    /* ===== 9. Email ===== */
    public static void emailBad() {
        for (Integer i = 0; i < 11; i++) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] {'swatisonone0303@gmail.com'});
            mail.setSubject('Test');
            mail.setPlainTextBody('Body');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
    public static void emailGood() {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] {'swatisonone0303@gmail.com'});
        mail.setSubject('Test');
        mail.setPlainTextBody('Body');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }

    /* ===== 10. Future Calls ===== */
    @future
    public static void futureExample() {
        System.debug('Future method executed');
    }
    public static void futureBad() {
        for (Integer i = 0; i < 51; i++) {
            futureExample();
        }
    }
    public static void futureGood() {
        futureExample();
    }

    /* ===== 11. Queueable ===== */
    public class MyQueueable implements Queueable {
        public void execute(QueueableContext context) {
            System.debug('Queueable running');
        }
    }
    public static void queueableBad() {
        for (Integer i = 0; i < 51; i++) {
            System.enqueueJob(new MyQueueable());
        }
    }
    public static void queueableGood() {
        System.enqueueJob(new MyQueueable());
    }

    /* ===== 12. Trigger Recursion Limit ===== 
    public static void triggerRecursionBad() {
        // This is dangerous — would require a trigger to call this again to exceed 16 depth
        // Not running in test to avoid org-wide disruption
        Account a = new Account(Name = 'Trigger Loop');
        insert a;
    }
    public static void triggerRecursionGood() {
        System.debug('Avoid recursion with static variables in triggers');
    }
*/
    /* ===== 13. Apex Test Queue Limit ===== 
    public static void testQueueBad() {
        // Would require Tooling API or ApexTestQueueItem inserts
        System.debug('Simulate adding >500 tests in 24h');
    }
    public static void testQueueGood() {
        System.debug('Run only required test classes');
    }
*/
    /* ===== 14. Max Rows from Database.getQueryLocator ===== */
    public static void queryLocatorBad() {
        Database.getQueryLocator('SELECT Id FROM Contact LIMIT 10001');
    }
    public static void queryLocatorGood() {
        Database.getQueryLocator('SELECT Id FROM Contact LIMIT 10000');
    }

    /*  15. Max Rows Per Apex Cursor 
    public static void cursorBad() {
        // Requires massive dataset in Batch Apex to hit 50M rows — not practical here
        System.debug('Would require huge dataset in Batch Apex');
    }
    public static void cursorGood() {
        System.debug('Keep batch scope & dataset manageable');
    }*/

    /* ========= Current Limits ========= */
    public static void showLimits() {
        System.debug('SOQL: ' + Limits.getQueries() + '/' + Limits.getLimitQueries());
        System.debug('DML: ' + Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements());
        System.debug('Heap: ' + Limits.getHeapSize() + '/' + Limits.getLimitHeapSize());
        System.debug('CPU: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime());
    }
}