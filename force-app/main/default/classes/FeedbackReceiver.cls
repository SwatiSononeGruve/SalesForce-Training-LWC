@RestResource(urlMapping='/FeedbackArchive')
global with sharing class FeedbackReceiver {

    @HttpPost
    global static String saveFeedback() {
        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();
        Map<String, Object> input = (Map<String, Object>) JSON.deserializeUntyped(body);

        Feedback_Archive__c archive = new Feedback_Archive__c();
        archive.Name = (String) input.get('Product');
        archive.Rating__c = (String) input.get('rating');
        archive.Feedback_Summary__c = (String) input.get('Summery');
        insert archive;
        return 'Success';
    }
}