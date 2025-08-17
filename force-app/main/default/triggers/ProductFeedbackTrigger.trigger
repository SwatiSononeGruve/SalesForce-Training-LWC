trigger ProductFeedbackTrigger on Product_Feedback__c (after insert) {
    Set<Id> feedbackIds = new Set<Id>();
    for (Product_Feedback__c fb : Trigger.new) {
        feedbackIds.add(fb.Id);
    }
    ProductFeedbackSender.sendFeedbackToTarget(feedbackIds);
}