@isTest
public class EnquiryServiceTest {
    
    /**
     * Test that beforeInsert sets default status to 'New'
     */
    @isTest
    static void testBeforeInsertSetsDefaultStatus() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        enquiries.add(new Enquiry__c(
            Name = 'Test Enquiry',
            Customer_Budget__c = 5000,
            OwnerId = UserInfo.getUserId()
        ));
        
        Test.startTest();
        EnquiryService.beforeInsert(enquiries);
        Test.stopTest();
        
        System.assertEquals('New', enquiries[0].Status__c, 'Status should be set to New');
    }
    
    /**
     * Test that beforeInsert does not override existing status
     */
    @isTest
    static void testBeforeInsertDoesNotOverrideStatus() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        enquiries.add(new Enquiry__c(
            Name = 'Test Enquiry',
            Customer_Budget__c = 5000,
            Status__c = 'In Progress',
            OwnerId = UserInfo.getUserId()
        ));
        
        Test.startTest();
        EnquiryService.beforeInsert(enquiries);
        Test.stopTest();
        
        System.assertEquals('In Progress', enquiries[0].Status__c, 'Status should not be overridden');
    }
    
    /**
     * Test that beforeInsert validates minimum budget
     */
    @isTest
    static void testBeforeInsertValidatesBudgetTooLow() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        enquiries.add(new Enquiry__c(
            Name = 'Low Budget Enquiry',
            Customer_Budget__c = 500,
            OwnerId = UserInfo.getUserId()
        ));
        
        Test.startTest();
        try {
            EnquiryService.beforeInsert(enquiries);
            System.assert(false, 'Should have thrown an error for low budget');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Customer budget must be at least'), 
                'Error message should mention budget requirement');
        }
        Test.stopTest();
    }
    
    /**
     * Test that beforeInsert validates null budget
     */
    @isTest
    static void testBeforeInsertValidatesNullBudget() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        enquiries.add(new Enquiry__c(
            Name = 'Null Budget Enquiry',
            OwnerId = UserInfo.getUserId()
        ));
        
        Test.startTest();
        try {
            EnquiryService.beforeInsert(enquiries);
            System.assert(false, 'Should have thrown an error for null budget');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Customer budget must be at least'), 
                'Error message should mention budget requirement');
        }
        Test.stopTest();
    }
    
    /**
     * Test that afterInsert creates follow-up tasks
     */
    @isTest
    static void testAfterInsertCreatesFollowupTasks() {
        // Create enquiry
        Enquiry__c enquiry = TestDataFactory.createEnquiryWithBudget(5000);
        insert enquiry;
        
        Test.startTest();
        List<Enquiry__c> newEnquiries = new List<Enquiry__c>{enquiry};
        EnquiryService.createFollowupTask(newEnquiries);
        Test.stopTest();
        
        List<Task> tasks = [SELECT Id, Subject, WhatId, OwnerId, ActivityDate, Status 
                           FROM Task WHERE WhatId = :enquiry.Id];
        
        System.assertEquals(1, tasks.size(), 'One task should be created');
        System.assertEquals('Follow up: ' + enquiry.Name, tasks[0].Subject, 'Task subject should match');
        System.assertEquals(enquiry.Id, tasks[0].WhatId, 'Task should be linked to enquiry');
        System.assertEquals(System.today().addDays(3), tasks[0].ActivityDate, 'Activity date should be 3 days from now');
        System.assertEquals('Not Started', tasks[0].Status, 'Task status should be Not Started');
    }
    
    /**
     * Test that createFollowupTask handles multiple enquiries
     */
    @isTest
    static void testAfterInsertCreatesMultipleTasks() {
        List<Enquiry__c> enquiries = TestDataFactory.createEnquiries(3);
        insert enquiries;
        
        Test.startTest();
        EnquiryService.createFollowupTask(enquiries);
        Test.stopTest();
        
        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId IN :enquiries];
        
        System.assertEquals(3, tasks.size(), 'Three tasks should be created');
    }
    
    /**
     * Test that createFollowupTask does nothing with empty list
     */
    @isTest
    static void testCreateFollowupTaskWithEmptyList() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        
        Test.startTest();
        EnquiryService.createFollowupTask(enquiries);
        Test.stopTest();
        
        List<Task> tasks = [SELECT Id FROM Task];
        System.assertEquals(0, tasks.size(), 'No tasks should be created for empty list');
    }
    
    /**
     * Test that beforeUpdate sets Closed_Date when status changes to Closed
     */
    @isTest
    static void testBeforeUpdateSetsClosedDate() {
        // Create and insert enquiry
        Enquiry__c enquiry = TestDataFactory.createEnquiryWithStatus('New');
        insert enquiry;
        
        // Create old map
        Map<Id, Enquiry__c> oldMap = new Map<Id, Enquiry__c>{
            enquiry.Id => new Enquiry__c(
                Id = enquiry.Id,
                Status__c = 'New',
                Closed_Date__c = null
            )
        };
        
        // Update status to Closed
        enquiry.Status__c = 'Closed';
        
        Test.startTest();
        List<Enquiry__c> newEnquiries = new List<Enquiry__c>{enquiry};
        EnquiryService.beforeUpdate(newEnquiries, oldMap);
        Test.stopTest();
        
        System.assertEquals(System.today(), enquiry.Closed_Date__c, 'Closed date should be set to today');
    }
    
    /**
     * Test that beforeUpdate does not set Closed_Date if status was already Closed
     */
    @isTest
    static void testBeforeUpdateDoesNotSetClosedDateIfAlreadyClosed() {
        Enquiry__c enquiry = TestDataFactory.createEnquiryWithStatus('Closed');
        enquiry.Closed_Date__c = System.today().addDays(-5);
        insert enquiry;
        
        Map<Id, Enquiry__c> oldMap = new Map<Id, Enquiry__c>{
            enquiry.Id => new Enquiry__c(
                Id = enquiry.Id,
                Status__c = 'Closed',
                Closed_Date__c = System.today().addDays(-5)
            )
        };
        
        enquiry.Status__c = 'Closed';
        
        Test.startTest();
        List<Enquiry__c> newEnquiries = new List<Enquiry__c>{enquiry};
        EnquiryService.beforeUpdate(newEnquiries, oldMap);
        Test.stopTest();
        
        System.assertEquals(System.today().addDays(-5), enquiry.Closed_Date__c, 'Closed date should not change');
    }
    
    /**
     * Test that beforeUpdate does not set Closed_Date if status is not changed to Closed
     */
    @isTest
    static void testBeforeUpdateDoesNotSetClosedDateIfStatusNotClosed() {
        Enquiry__c enquiry = TestDataFactory.createEnquiryWithStatus('New');
        insert enquiry;
        
        Map<Id, Enquiry__c> oldMap = new Map<Id, Enquiry__c>{
            enquiry.Id => new Enquiry__c(
                Id = enquiry.Id,
                Status__c = 'New',
                Closed_Date__c = null
            )
        };
        
        enquiry.Status__c = 'In Progress';
        
        Test.startTest();
        List<Enquiry__c> newEnquiries = new List<Enquiry__c>{enquiry};
        EnquiryService.beforeUpdate(newEnquiries, oldMap);
        Test.stopTest();
        
        System.assertEquals(null, enquiry.Closed_Date__c, 'Closed date should remain null');
    }
    
    /**
     * Integration test for complete enquiry lifecycle
     */
    @isTest
    static void testEnquiryLifecycle() {
        // Create enquiry with valid budget
        Enquiry__c enquiry = TestDataFactory.createEnquiryWithBudget(8000);
        
        Test.startTest();
        insert enquiry;
        
        // Verify default status was set
        enquiry = [SELECT Status__c FROM Enquiry__c WHERE Id = :enquiry.Id];
        System.assertEquals('New', enquiry.Status__c, 'Status should default to New');
        
        // Verify follow-up task was created
        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId = :enquiry.Id];
        System.assertEquals(1, tasks.size(), 'Follow-up task should be created');
        
        // Update to Closed
        enquiry.Status__c = 'Closed';
        update enquiry;
        
        // Verify closed date was set
        enquiry = [SELECT Status__c, Closed_Date__c FROM Enquiry__c WHERE Id = :enquiry.Id];
        System.assertEquals('Closed', enquiry.Status__c, 'Status should be Closed');
        System.assertEquals(System.today(), enquiry.Closed_Date__c, 'Closed date should be today');
        
        Test.stopTest();
    }
}
