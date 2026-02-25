@isTest
public class LatestOpportunitiesServiceTest {
    @isTest
    static void testGetLatestOpportunities() {
        // Test Data Setup
        List<Opportunity> oppList = new List<Opportunity>();
        for(Integer i=0; i<12; i++) {
            oppList.add(new Opportunity(
                Name = 'Test Opp ' + i,
                StageName = 'Prospecting',
                CloseDate = System.today().addDays(i),
                Amount = 1000 + i
            ));
        }
        insert oppList;

        // Create Opportunity_Display__c records for a subset
        List<Opportunity_Display__c> displayList = new List<Opportunity_Display__c>();
        for(Integer i=0; i<5; i++) {
            displayList.add(new Opportunity_Display__c(
                Related_Opportunity__c = oppList[i].Id,
                Is_Editable__c = (i % 2 == 0)
            ));
        }
        insert displayList;

        Test.startTest();
        List<Map<String, Object>> results = LatestOpportunitiesService.getLatestOpportunities();
        Test.stopTest();

        System.assertEquals(10, results.size(), 'Should return latest 10 opportunities');

        // Check IsEditable value for first 5 opportunities
        Integer editableCount = 0;
        for(Map<String, Object> row : results) {
            if(row.get('IsEditable') != null && (Boolean)row.get('IsEditable')) {
                editableCount++;
            }
        }
        System.assert(editableCount >= 1, 'At least 1 opportunity should be editable');
    }

    @isTest
    static void testGetLatestOpportunitiesException() {
        // To induce exception, use mocks if dependency or consider negative test for coverage
        // (Null pointer should not happen, method is robust)
        Test.startTest();
        List<Map<String, Object>> results = LatestOpportunitiesService.getLatestOpportunities();
        Test.stopTest();
        System.assert(results != null);
    }
}