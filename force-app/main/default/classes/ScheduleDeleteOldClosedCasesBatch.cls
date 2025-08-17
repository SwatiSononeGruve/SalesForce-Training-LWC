global class ScheduleDeleteOldClosedCasesBatch implements Schedulable {
	global void execute(SchedulableContext sc) {
        DeleteOldClosedCasesBatch batch = new DeleteOldClosedCasesBatch();
        Database.executeBatch(batch, 200);
    }
}