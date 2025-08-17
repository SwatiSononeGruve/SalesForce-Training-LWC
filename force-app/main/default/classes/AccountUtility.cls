public class AccountUtility {
    public static void viewAnnualRevenue() {
        // Step 1: Query the name and annual revenue fields from Account
        List<Account> accountsList = [SELECT Name, AnnualRevenue FROM Account];
        
        // Step 2: Loop through the query results
        for (Account acc : accountsList) {
            // Step 3: Concatenate Name and Annual Revenue
            String acctRev = acc.Name + ' : ' + acc.AnnualRevenue;
            
            // Step 4: Print to debug log
            System.debug(acctRev);
        }
    }
}