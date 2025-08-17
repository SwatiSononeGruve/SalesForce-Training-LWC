public class AccountIndustryAsyncUpdater implements Queueable {
    private Set<Id> accountIds;

    public AccountIndustryAsyncUpdater(Set<Id> accountIds) {
        this.accountIds = accountIds;
    }

    public void execute(QueueableContext context) {
        List<Account> accountsToUpdate = [SELECT Id, Industry FROM Account WHERE Id IN :accountIds];
        for (Account acc : accountsToUpdate) {
            acc.Industry = 'Enterprise';
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    public static void enqueueAccountIndustryUpdate(Set<Id> accountIds) {
        System.enqueueJob(new AccountIndustryAsyncUpdater(accountIds));
    }
}