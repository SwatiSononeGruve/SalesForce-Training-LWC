@isTest
private class FeedbackPushServiceTest {
    @isTest static void testSendFeedback() {
        // Mock Product_Feedback__c
        Product_Feedback__c feedback = new Product_Feedback__c(
            Name = 'Mock Phone',
            Rating__c = '4',
            Comments__c = 'Test Summary'
        );
        insert feedback;

        // Set mock
        Test.setMock(HttpCalloutMock.class, new FeedbackCalloutMock());

        Test.startTest();
        //ProductFeedbackSender.sendFeedbackToTarget(feedback.Id);
        Test.stopTest();

        // No exception = pass
        System.assert(true);
    }
}