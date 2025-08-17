@isTest
private class ScheduleDeleteOldClosedCasesBatchTest {

    @isTest
    static void testScheduledBatchExecution() {
        // Name for the scheduled job
        String jobName = 'TestScheduledBatchJob';

        // Schedule to run 3 minutes from now
        String CRON_EXP = '0 3 * * * ?';

        // Schedule the job
        Test.startTest();
        String jobId = System.schedule(jobName, CRON_EXP, new ScheduleDeleteOldClosedCasesBatch());
        Test.stopTest(); // Forces execution of scheduled job and batch

        // Optionally, assert the job was scheduled
        System.assertNotEquals(null, jobId, 'Job ID should not be null');
    }
}