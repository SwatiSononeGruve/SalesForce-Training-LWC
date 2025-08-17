public class ProductFeedbackSender {
    
    @future(callout=true)
    public static void sendFeedbackToTarget(Set<Id> feedbackIds) {
        List<Product_Feedback__c> feedbackList = [
            SELECT Id, Name, Rating__c, Comments__c, Submitted_By__c
            FROM Product_Feedback__c
            WHERE Id IN :feedbackIds
        ];

        for (Product_Feedback__c fb : feedbackList) {
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:FeedBackApi/services/apexrest/FeedbackReceiver');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');

            Map<String, Object> feedbackMap = new Map<String, Object>{
                'ProductName' => fb.Id,
                'Name' => fb.Name,
                'Rating' => fb.Rating__c,
                'Comments' => fb.Comments__c,
                'SubmittedBy' => fb.Submitted_By__c
            };

            req.setBody(JSON.serialize(feedbackMap));

            Http http = new Http();
            try {
                HttpResponse res = http.send(req);
                System.debug('Response: ' + res.getBody());
            } catch (Exception e) {
                System.debug('Error sending feedback: ' + e.getMessage());
            }
        }
    }
}