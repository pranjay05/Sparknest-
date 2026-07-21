public with sharing class EnquiryTriggerHandler {
 
    public static void beforeInsert(List<Enquiry__c> newEnquiries) {

        EnquiryService.beforeInsert(newEnquiries);

    }
 
    public static void afterInsert(List<Enquiry__c> newEnquiries) {

        EnquiryService.createFollowupTask(newEnquiries);

    }
 
    public static void beforeUpdate(List<Enquiry__c> newEnquiries, Map<Id, Enquiry__c> oldMap) {

        EnquiryService.beforeUpdate(newEnquiries, oldMap);

    }

}
