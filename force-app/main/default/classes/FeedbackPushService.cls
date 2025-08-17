public with sharing class FeedbackPushService {
    public static void sendFeedback(Id feedbackId) {
        Product_Feedback__c feedback = [SELECT Name, Rating__c, Comments__c FROM Product_Feedback__c WHERE Id = :feedbackId LIMIT 1];

        Map<String, Object> payload = new Map<String, Object>{
            'productName' => feedback.Name,
            'rating'      => feedback.Rating__c,
            'summary'     => feedback.Comments__c
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TargetOrgCredential/services/apexrest/feedbackReceiver');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug('Response: ' + res.getBody());
    }
}