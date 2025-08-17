public class CaseEscalationJob implements Schedulable {
    public void execute(SchedulableContext ctx) {
        Date thresholdDate = Date.today().addDays(-2);
        //DateTime thresholdDate = System.now().addHours(-20);

        List<Case> casesToEscalate = [
            SELECT Id, Status, Priority, CreatedDate 
            FROM Case 
            WHERE Status = 'New' AND CreatedDate <= :thresholdDate
        ];

        for (Case c : casesToEscalate) {
            
           	if(c.Priority == 'Low'){
                c.Priority = 'Medium';
            }else if(c.Priority == 'Low'){
                c.Priority = 'High';
            }
            //c.Priority = 'High';
        }

        if (!casesToEscalate.isEmpty()) {
            update casesToEscalate;
        }
    }
}