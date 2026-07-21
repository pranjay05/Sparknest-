global class CloseStaleEnquiryBatch implements Database.Batchable<SObject> {
 
    global Database.QueryLocator start(Database.BatchableContext bc) {
 
        return Database.getQueryLocator(

            'SELECT Id, Status__c, Enquiry_Date__c, Closed_Date__c ' +

            'FROM Enquiry__c ' +

            'WHERE Status__c = \'In Progress\' ' +

            'AND Enquiry_Date__c <= LAST_N_DAYS:30'

        );

    }
 
    global void execute(Database.BatchableContext bc, List<SObject> scope) {
 
        List<Enquiry__c> enquiries = (List<Enquiry__c>)scope;
 
        for (Enquiry__c enq : enquiries) {

            enq.Status__c = 'Closed';

            enq.Closed_Date__c = Date.today();

        }
 
        if (!enquiries.isEmpty()) {

            update enquiries;

        }

    }
 
    global void finish(Database.BatchableContext bc) {

        System.debug('Batch Completed Successfully');

    }

}
