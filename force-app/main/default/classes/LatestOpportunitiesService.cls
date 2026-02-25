/**
 * LatestOpportunitiesService
 *
 * @description Service class to fetch the latest 10 Opportunities and evaluate editability via Opportunity_Display__c.
 *              Ensures bulkification and supports error handling. Includes method for LWC/Aura use-case to display opportunities with editable flag.
 * @author [Your Name]
 * @date [Date]
 */
public with sharing class LatestOpportunitiesService {

    /**
     * Retrieves the latest 10 opportunities and their editability status
     * @return List<Map<String, Object>> - Each entry contains:
     *      OpportunityId: Id,
     *      OpportunityName: String,
     *      Amount: Decimal,
     *      CloseDate: Date,
     *      StageName: String,
     *      IsEditable: Boolean
     */
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getLatestOpportunities() {
        List<Map<String, Object>> results = new List<Map<String, Object>>();
        try {
            // Fetch the latest 10 Opportunity records
            List<Opportunity> opptys = [
                SELECT Id, Name, Amount, CloseDate, StageName
                FROM Opportunity
                ORDER BY CreatedDate DESC
                LIMIT 10
            ];
            Set<Id> oppIds = new Set<Id>();
            for(Opportunity o : opptys){
                oppIds.add(o.Id);
            }
            // Fetch related Opportunity_Display__c records
            Map<Id, Opportunity_Display__c> oppDispMap = new Map<Id, Opportunity_Display__c>();
            if(!oppIds.isEmpty()){
                for(Opportunity_Display__c od : [SELECT Id, Related_Opportunity__c, Is_Editable__c FROM Opportunity_Display__c WHERE Related_Opportunity__c IN :oppIds]){
                    oppDispMap.put(od.Related_Opportunity__c, od);
                }
            }
            for(Opportunity o : opptys) {
                Boolean isEditable = false;
                if(oppDispMap.containsKey(o.Id) && oppDispMap.get(o.Id).Is_Editable__c != null){
                    isEditable = oppDispMap.get(o.Id).Is_Editable__c;
                }
                results.add(new Map<String, Object>{
                    'OpportunityId' => o.Id,
                    'OpportunityName' => o.Name,
                    'Amount' => o.Amount,
                    'CloseDate' => o.CloseDate,
                    'StageName' => o.StageName,
                    'IsEditable' => isEditable
                });
            }
        }catch(Exception ex){
            // Logging Exception (modify log mechanism if needed)
            System.debug('Exception in LatestOpportunitiesService.getLatestOpportunities: ' + ex.getMessage());
            throw new AuraHandledException('An error occurred while fetching Opportunities.');
        }
        return results;
    }
}