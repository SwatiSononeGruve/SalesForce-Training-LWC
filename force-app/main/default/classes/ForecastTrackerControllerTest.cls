@IsTest
private class ForecastTrackerControllerTest {
    
    @TestSetup
    static void setupData() {
        // Use an active user as the owner
        User u = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Opportunity> opps = new List<Opportunity>();

        // Quarter 2 (calendar) - Apr to Jun
        opps.add(new Opportunity(
            Name = 'Pipeline Opp',
            StageName = 'Prospecting',
            Amount = 10000,
            Probability = 10,
            CloseDate = Date.newInstance(2025, 4, 15),
            OwnerId = u.Id
        ));
        opps.add(new Opportunity(
            Name = 'Best Case Opp',
            StageName = 'Needs Analysis',
            Amount = 20000,
            Probability = 40,
            CloseDate = Date.newInstance(2025, 5, 10),
            OwnerId = u.Id
        ));
        opps.add(new Opportunity(
            Name = 'Commit Opp',
            StageName = 'Proposal/Price Quote',
            Amount = 30000,
            Probability = 75,
            CloseDate = Date.newInstance(2025, 6, 20),
            OwnerId = u.Id
        ));
        opps.add(new Opportunity(
            Name = 'Closed Won Opp',
            StageName = 'Closed Won',
            Amount = 15000,
            Probability = 100,
            //IsWon = true,
            CloseDate = Date.newInstance(2025, 5, 25),
            OwnerId = u.Id
        ));
        opps.add(new Opportunity(
            Name = 'Closed Lost Opp',
            StageName = 'Closed Lost',
            Amount = 5000,
            Probability = 0,
            //IsWon = false,
            CloseDate = Date.newInstance(2025, 4, 5),
            OwnerId = u.Id
        ));

        insert opps;
    }

    @IsTest
    static void testGetForecastForQuarter_Calendar() {
        Test.startTest();
        ForecastTrackerController.ForecastResult result = 
            ForecastTrackerController.getForecastForQuarter(2, 2025, false, null);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(2, result.calendarQuarter, 'Calendar quarter should match');
        System.assert(result.totalExpected > 0, 'Expected revenue should be > 0');
        System.assert(result.totalActual >= 0, 'Actual revenue should be >= 0');
        System.assert(!result.buckets.isEmpty(), 'Buckets should not be empty');
    }

    @IsTest
    static void testGetForecastForQuarter_Fiscal() {
        Test.startTest();
        ForecastTrackerController.ForecastResult result = 
            ForecastTrackerController.getForecastForQuarter(2, 2025, true, null);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.fiscalQuarter >= 1 && result.fiscalQuarter <= 4, 'Fiscal quarter should be valid');
        System.assert(result.totalExpected > 0, 'Expected revenue should be > 0');
    }

    @IsTest
    static void testWithOwnerFilter() {
        User u = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Test.startTest();
        ForecastTrackerController.ForecastResult result = 
            ForecastTrackerController.getForecastForQuarter(2, 2025, false, u.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        for (ForecastTrackerController.BucketSummary bs : result.buckets) {
            for (ForecastTrackerController.OppRow row : bs.opportunities) {
                System.assertEquals(u.Id, row.OwnerId, 'All opportunities should match the filtered owner');
            }
        }
    }

    @IsTest
    static void testEmptyData() {
        Test.startTest();
        ForecastTrackerController.ForecastResult result = 
            ForecastTrackerController.getForecastForQuarter(1, 2030, false, null);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(0, result.totalExpected, 'No expected revenue should be present');
        System.assertEquals(0, result.totalActual, 'No actual revenue should be present');
    }
}