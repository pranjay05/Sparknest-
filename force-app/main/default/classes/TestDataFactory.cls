@isTest
public class TestDataFactory {
    
    /**
     * Creates test Enquiry records
     * @param count Number of enquiry records to create
     * @return List of Enquiry__c records
     */
    public static List<Enquiry__c> createEnquiries(Integer count) {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        
        for (Integer i = 0; i < count; i++) {
            enquiries.add(new Enquiry__c(
                Name = 'Test Enquiry ' + i,
                Customer_Budget__c = 5000 + (i * 1000),
                Status__c = 'New',
                OwnerId = UserInfo.getUserId()
            ));
        }
        
        return enquiries;
    }
    
    /**
     * Creates test Enquiry with specific budget
     * @param budget Customer budget amount
     * @return Enquiry__c record
     */
    public static Enquiry__c createEnquiryWithBudget(Decimal budget) {
        return new Enquiry__c(
            Name = 'Budget Test Enquiry',
            Customer_Budget__c = budget,
            OwnerId = UserInfo.getUserId()
        );
    }
    
    /**
     * Creates test Enquiry with specific status
     * @param status Enquiry status
     * @return Enquiry__c record
     */
    public static Enquiry__c createEnquiryWithStatus(String status) {
        return new Enquiry__c(
            Name = 'Status Test Enquiry',
            Customer_Budget__c = 5000,
            Status__c = status,
            OwnerId = UserInfo.getUserId()
        );
    }
    
    /**
     * Creates test Tasks
     * @param count Number of task records to create
     * @param whatId Related record ID
     * @return List of Task records
     */
    public static List<Task> createTasks(Integer count, Id whatId) {
        List<Task> tasks = new List<Task>();
        
        for (Integer i = 0; i < count; i++) {
            tasks.add(new Task(
                Subject = 'Test Task ' + i,
                WhatId = whatId,
                Status = 'Not Started',
                ActivityDate = System.today().addDays(i)
            ));
        }
        
        return tasks;
    }
}
