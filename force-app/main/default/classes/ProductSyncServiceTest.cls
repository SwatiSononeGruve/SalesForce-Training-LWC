@isTest
private class ProductSyncServiceTest {
    @isTest static void testFetchProducts() {
        Test.setMock(HttpCalloutMock.class, new ProductSyncMock());

        Test.startTest();
        ProductSyncService.fetchProducts();
        Test.stopTest();

        // Assert that products were inserted
        List<Product2> products = [SELECT Name, Description FROM Product2 WHERE Name LIKE 'Mock Phone%'];
        System.assertEquals(2, products.size());
        System.assert(products[0].Description.contains('Color'));
    }
}