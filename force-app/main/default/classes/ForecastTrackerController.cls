public with sharing class ForecastTrackerController {

    public class OppRow {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String StageName;
        @AuraEnabled public Decimal Amount;
        @AuraEnabled public Decimal Probability;
        @AuraEnabled public Date CloseDate;
        @AuraEnabled public Boolean IsWon;
        @AuraEnabled public String OwnerId;
    }

    public class BucketSummary {
        @AuraEnabled public String bucketName;
        @AuraEnabled public Decimal expectedRevenue = 0;
        @AuraEnabled public Decimal actualRevenue = 0;
        @AuraEnabled public Integer oppCount = 0;
        @AuraEnabled public Decimal accuracyPercent = 0;
        @AuraEnabled public List<OppRow> opportunities = new List<OppRow>();
    }

    public class ForecastResult {
        @AuraEnabled public Integer calendarQuarter;
        @AuraEnabled public Integer fiscalQuarter;
        @AuraEnabled public Integer fiscalYear;
        @AuraEnabled public Date quarterStart;
        @AuraEnabled public Date quarterEnd;
        @AuraEnabled public Decimal totalExpected = 0;
        @AuraEnabled public Decimal totalActual = 0;
        @AuraEnabled public List<BucketSummary> buckets = new List<BucketSummary>();
    }

    @AuraEnabled(cacheable=true)
    public static ForecastResult getForecastForQuarter(Integer quarter, Integer year, Boolean useFiscal, Id ownerId) {
        System.debug('=== getForecastForQuarter CALLED ===');
        System.debug('Input quarter: ' + quarter + ', year: ' + year + ', useFiscal: ' + useFiscal + ', ownerId: ' + ownerId);

        if (quarter == null || quarter < 1 || quarter > 4) {
            throw new AuraHandledException('Quarter must be between 1 and 4.');
        }
        if (year == null || year < 2000) {
            throw new AuraHandledException('Invalid year.');
        }

        Integer fiscalStartMonth = getFiscalStartMonth();
        System.debug('Fiscal start month: ' + fiscalStartMonth);

        DateRange dr = getQuarterDateRange(quarter, year, useFiscal, fiscalStartMonth);
        System.debug('Calculated Date Range: Start=' + dr.startDate + ', End=' + dr.endDate);

        List<Opportunity> opps = fetchOpportunities(dr.startDate, dr.endDate, ownerId);
        System.debug('Total Opportunities fetched: ' + opps.size());

        Map<String,String> stageToBucket = getStageToBucketMap();
        System.debug('Stage-to-Bucket Mapping: ' + stageToBucket);

        Map<String, BucketSummary> bucketMap = new Map<String, BucketSummary>();
        Set<String> definedBuckets = new Set<String>{'Pipeline','Best Case','Commit','Closed Won','Other'};
        for (String b : definedBuckets) {
            BucketSummary bs = new BucketSummary();
            bs.bucketName = b;
            bucketMap.put(b, bs);
        }

        Decimal totalExpected = 0;
        Decimal totalActual = 0;

        for (Opportunity o : opps) {
            String stage = (o.StageName == null) ? 'Unknown' : o.StageName;
            String bucket = stageToBucket.containsKey(stage) ? stageToBucket.get(stage) : 'Other';

            BucketSummary bs = bucketMap.get(bucket);
            if (bs == null) {
                bs = new BucketSummary(); 
                bs.bucketName = bucket;
                bucketMap.put(bucket, bs);
            }

            Decimal probability = (o.Probability == null) ? 0 : o.Probability;
            Decimal amount = (o.Amount == null) ? 0 : o.Amount;

            Decimal expected = (amount * probability) / 100;
            Decimal actual = (o.IsWon == true) ? amount : 0;

            bs.expectedRevenue += expected;
            bs.actualRevenue += actual;
            bs.oppCount++;

            OppRow r = new OppRow();
            r.Id = o.Id; 
            r.Name = o.Name; 
            r.StageName = o.StageName; 
            r.Amount = amount;
            r.Probability = probability; 
            r.CloseDate = o.CloseDate; 
            r.IsWon = o.IsWon; 
            r.OwnerId = o.OwnerId;
            bs.opportunities.add(r);

            totalExpected += expected;
            totalActual += actual;

            System.debug('Processed Opportunity: ' + o.Name + 
                         ', Stage=' + stage + 
                         ', Bucket=' + bucket + 
                         ', Amount=' + amount + 
                         ', Probability=' + probability + 
                         ', Expected=' + expected + 
                         ', Actual=' + actual);
        }

        for (BucketSummary bs : bucketMap.values()) {
            if (bs.expectedRevenue > 0) {
                bs.accuracyPercent = (bs.actualRevenue / bs.expectedRevenue) * 100;
            } else {
                bs.accuracyPercent = 0;
            }
            System.debug('Bucket: ' + bs.bucketName + 
                         ', OppCount=' + bs.oppCount + 
                         ', Expected=' + bs.expectedRevenue + 
                         ', Actual=' + bs.actualRevenue + 
                         ', Accuracy%=' + bs.accuracyPercent);
        }

        ForecastResult res = new ForecastResult();
        res.calendarQuarter = quarter;

        if (useFiscal) {
            FQ fqData = convertToFiscalQuarter(quarter, year, fiscalStartMonth);
            res.fiscalQuarter = fqData.quarterNum;
            res.fiscalYear = fqData.fiscalYear;
        } else {
            res.fiscalQuarter = quarter;
            res.fiscalYear = year;
        }

        res.quarterStart = dr.startDate;
        res.quarterEnd = dr.endDate;
        res.totalExpected = totalExpected;
        res.totalActual = totalActual;

        System.debug('Final Totals: Expected=' + totalExpected + ', Actual=' + totalActual);

        List<String> order = new List<String>{'Pipeline','Best Case','Commit','Closed Lost','Other'};
        for (String k : order) {
            if (bucketMap.containsKey(k)) res.buckets.add(bucketMap.get(k));
        }
        for (String k : bucketMap.keySet()) {
            if (!order.contains(k)) res.buckets.add(bucketMap.get(k));
        }

        System.debug('=== ForecastResult ready to return ===');
        System.debug(res);
        return res;
    }

    private class DateRange {
        public Date startDate;
        public Date endDate;
        public DateRange(Date s, Date e) { 
            startDate = s; 
            endDate = e; 
        }
    }

    private static DateRange getQuarterDateRange(Integer quarter, Integer year, Boolean useFiscal, Integer fiscalStartMonth) {
        if (useFiscal == null) useFiscal = false;
        if (fiscalStartMonth == null || fiscalStartMonth < 1 || fiscalStartMonth > 12) fiscalStartMonth = 1;

        Integer startMonth;
        Integer startYear = year;

        if (!useFiscal) {
            startMonth = 1 + (quarter - 1) * 3;
            Date start = Date.newInstance(year, startMonth, 1);
            Date endl = start.addMonths(3).addDays(-1);
            return new DateRange(start, endl);
        } else {
            Integer rawMonth = fiscalStartMonth + (quarter - 1) * 3;
            if (rawMonth <= 12) {
                startMonth = rawMonth;
                startYear = year;
            } else {
                startMonth = rawMonth - 12;
                startYear = year;
            }
            Date start = Date.newInstance(startYear, startMonth, 1);
            Date endl = start.addMonths(3).addDays(-1);
            return new DateRange(start, endl);
        }
    }

    private class FQ {
        public Integer quarterNum;
        public Integer fiscalYear;
        public FQ(Integer q, Integer y) { quarterNum = q; fiscalYear = y; }
    }

    private static FQ convertToFiscalQuarter(Integer quarter, Integer year, Integer fiscalStartMonth) {
        Integer calStartMonth = 1 + (quarter - 1) * 3;
        Integer offset = calStartMonth - fiscalStartMonth;
        while (offset < 0) offset += 12;
        offset = Math.mod(offset, 12);
        Integer fq = (offset / 3) + 1;
        Integer fy = year;
        if (calStartMonth < fiscalStartMonth) fy = year + 1;
        return new FQ(fq, fy);
    }

    private static Map<String,String> getStageToBucketMap() {
        Map<String,String> m = new Map<String,String>();
        m.put('Prospecting','Pipeline');
        m.put('Qualification','Pipeline');
        m.put('Needs Analysis','Best Case');
        m.put('Value Proposition','Best Case');
        m.put('Id. Decision Makers','Best Case');
        m.put('Perception Analysis','Best Case');
        m.put('Proposal/Price Quote','Commit');
        m.put('Negotiation/Review','Commit');
        
        return m;
    }

    private static List<Opportunity> fetchOpportunities(Date startDt, Date endDt, Id ownerId) {
        String baseQuery = 'SELECT Id, Name, StageName, Amount, Probability, CloseDate, OwnerId, IsWon ' +
                           'FROM Opportunity WHERE CloseDate >= :startDt AND CloseDate <= :endDt';
        if (ownerId != null) {
            baseQuery += ' AND OwnerId = :ownerId';
        }
        baseQuery += ' ORDER BY StageName, Amount DESC';
        List<Opportunity> results = Database.query(baseQuery);
        System.debug('Fetched Opportunities: ' + results);
        return results;
    }

    private static Integer getFiscalStartMonth() {
        return 1; // Default Jan
    }
}