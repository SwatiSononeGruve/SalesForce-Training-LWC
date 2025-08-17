trigger CasePriorityEscalationTrigger on Case (before update) {
    CasePriorityEscalationTriggerHandler.escalateUnattendedCases(Trigger.new, Trigger.oldMap);
}