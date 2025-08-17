@isTest
global class ProductSyncMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);

        String responseBody = '[' +
            '{"id":"1","name":"Mock Phone 1","data":{"color":"Black","capacity":"64 GB"}},' +
            '{"id":"2","name":"Mock Phone 2","data":null}' +
        ']';

        res.setBody(responseBody);
        return res;
    }
}