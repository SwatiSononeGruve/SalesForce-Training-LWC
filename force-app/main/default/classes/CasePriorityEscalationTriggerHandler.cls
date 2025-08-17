public class CasePriorityEscalationTriggerHandler {
    public static void escalateUnattendedCases(List<Case> newCases, Map<Id, Case> oldMap) {
        for (Case c : newCases) {
            Case oldC = oldMap.get(c.Id);

            if (c.Status == oldC.Status && Date.today().daysBetween(c.CreatedDate.date()) >= 2) {
                c.Priority = 'High';
            }
        }
    }
}