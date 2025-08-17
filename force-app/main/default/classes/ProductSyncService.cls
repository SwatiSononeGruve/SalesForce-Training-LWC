public with sharing class ProductSyncService {
    public static void fetchProducts() {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://api.restful-api.dev/objects');
        request.setMethod('GET');

        HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            List<Object> jsonList = (List<Object>) JSON.deserializeUntyped(response.getBody());
            List<Product2> productList = new List<Product2>();

            for (Object obj : jsonList) {
                Map<String, Object> productMap = (Map<String, Object>) obj;
                String name = (String) productMap.get('name');
                Map<String, Object> data = (Map<String, Object>) productMap.get('data');

                Product2 p = new Product2();
                p.Name = name;

                if (data != null) {
                    String color = (String) data.get('color');
                    String storage = (String) data.get('capacity');

                    // Optionally store individually in custom fields if you still have them
                    //p.Color__c = color;
                    //p.Storage__c = storage;

                    // Set Description field with combined info
                    p.Description = 'Color: ' + (color != null ? color : 'N/A') +
                                    ', Storage: ' + (storage != null ? storage : 'N/A');
                }

                productList.add(p);
            }

            if (!productList.isEmpty()) {
                insert productList;
            }
        }
    }
}