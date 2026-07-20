public class QuickLeadConverter {
    
    @InvocableMethod(label='Convert Lead Instantly' description='Converts a lead without showing the conversion UI screen.')
    public static void convertLeads(List<Id> leadIds) {
        if (leadIds == null || leadIds.isEmpty()) return;
        
        List<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();
        
        // Find the "Converted" status label defined in your org's Lead settings
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        
        for (Id leadId : leadIds) {
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(leadId);
            lc.setConvertedStatus(convertStatus.MasterLabel);
            
            // Optional: Uncomment the line below if you do NOT want to create an Opportunity
            // lc.setDoNotCreateOpportunity(true); 
            
            leadConverts.add(lc);
        }
        
        if (!leadConverts.isEmpty()) {
            // Execute the conversion
            List<Database.LeadConvertResult> results = Database.convertLead(leadConverts);
            
            // Check for errors to help you debug if validation rules block it
            for (Database.LeadConvertResult result : results) {
                if (!result.isSuccess()) {
                    String errorMsg = 'Lead Conversion Failed: ' + result.getErrors()[0].getMessage();
                    System.debug(errorMsg);
                    throw new AuraHandledException(errorMsg);
                }
            }
        }
    }
}