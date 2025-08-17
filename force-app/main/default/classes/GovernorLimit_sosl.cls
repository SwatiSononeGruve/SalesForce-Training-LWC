public class GovernorLimit_sosl {
    public static void createAccountsForSOSL(Integer count) {
        List<Account> accs = new List<Account>();
        for (Integer i = 0; i < count; i++) {
            accs.add(new Account(Name = 'swati ' + i));
        }
        insert accs;
    }
    //SOSL Query Count Limit 20
    public static void soslGood() {
        List<List<SObject>> results = Search.query(
            'FIND {swati} RETURNING Account(Id, Name)'
        );
        System.debug('Total lists returned: ' + results.size());
    }
    //Fixes
    public static void soslBad() {
        for (Integer i = 0; i < 21; i++) {
            Search.query('FIND {swati} RETURNING Account(Id)');
        }
    }
    // SOSL Single Query Record Limit (2,000)
    public static void soslRecordLimitGood() {
        Search.query('FIND {swati} RETURNING Account(Id, Name LIMIT 2000)');
    }
     //Fixes
    public static void soslRecordLimitBad() {
        Search.query('FIND {swati} RETURNING Account(Id, Name LIMIT 2001)');
    }
}