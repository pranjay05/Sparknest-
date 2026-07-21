public with sharing class EnquiryService {
 
    public static void beforeInsert(List<Enquiry__c> newEnquiries) {
 
        for (Enquiry__c enquiry : newEnquiries) {
 
            if (String.isBlank(enquiry.Status__c)) {

                enquiry.Status__c = 'New';

            }
 
            if (enquiry.Customer_Budget__c == null ||

                enquiry.Customer_Budget__c < 1000) {
 
                enquiry.Customer_Budget__c.addError(

                    'Customer budget must be at least ₹1,000'

                );

            }

        }

    }
 
    public static void createFollowupTask(List<Enquiry__c> newEnquiries) {
 
        List<Task> tasksToInsert = new List<Task>();
 
        for (Enquiry__c enquiry : newEnquiries) {
 
            Task t = new Task();

            t.Subject = 'Follow up: ' + enquiry.Name;   

            t.WhatId = enquiry.Id;

            t.OwnerId = enquiry.OwnerId;

            t.ActivityDate = System.today().addDays(3);

            t.Status = 'Not Started';
 
            tasksToInsert.add(t);

        }
 
        if (!tasksToInsert.isEmpty()) {

            insert tasksToInsert;

        }

    }
 
    public static void beforeUpdate(List<Enquiry__c> newEnquiries,

                                    Map<Id, Enquiry__c> oldMap) {
 
        for (Enquiry__c enquiry : newEnquiries) {
 
            Enquiry__c oldEnquiry = oldMap.get(enquiry.Id);
 
            if (oldEnquiry.Status__c != 'Closed' &&

                enquiry.Status__c == 'Closed') {
 
                enquiry.Closed_Date__c = System.today();

            }

        }

    }

}
