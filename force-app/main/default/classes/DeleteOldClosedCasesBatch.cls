global class DeleteOldClosedCasesBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            'SELECT Id FROM Case WHERE Status = \'Closed\' AND CreatedDate < LAST_N_DAYS:1'
        );
        /*
        DateTime cutoff = System.now().addDays(-1);

        // Return query locator with dynamic binding
        return Database.getQueryLocator([
            SELECT Id FROM Case 
            WHERE Status = 'Closed' 
            AND CreatedDate < :cutoff
        ]);*/
    }

    global void execute(Database.BatchableContext BC, List<Case> scope) {
        try {
            delete scope;
        } catch (Exception e) {
            // Optionally log failed deletions
            System.debug('Failed to delete some cases: ' + e.getMessage());
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Finished deleting old closed cases.');
    }
}