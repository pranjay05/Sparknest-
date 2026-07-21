@isTest
public class CloseStaleEnquiryBatchTest {
    
    /**
     * Test that batch processes stale enquiries correctly
     */
    @isTest
    static void testCloseStaleEnquiriesBatch() {
        // Create test enquiries
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        
        // Stale enquiry (created more than 30 days ago, In Progress)
        enquiries.add(new Enquiry__c(
            Name = 'Stale Enquiry',
            Status__c = 'In Progress',
            Enquiry_Date__c = System.today().addDays(-35),
            OwnerId = UserInfo.getUserId()
        ));
        
        // Recent enquiry (created less than 30 days ago, should not be closed)
        enquiries.add(new Enquiry__c(
            Name = 'Recent Enquiry',
            Status__c = 'In Progress',
            Enquiry_Date__c = System.today().addDays(-15),
            OwnerId = UserInfo.getUserId()
        ));
        
        // Already closed enquiry (should not be processed)
        enquiries.add(new Enquiry__c(
            Name = 'Closed Enquiry',
            Status__c = 'Closed',
            Enquiry_Date__c = System.today().addDays(-35),
            Closed_Date__c = System.today().addDays(-5),
            OwnerId = UserInfo.getUserId()
        ));
        
        insert enquiries;
        
        Test.startTest();
        CloseStaleEnquiryBatch batch = new CloseStaleEnquiryBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Verify results
        List<Enquiry__c> updatedEnquiries = [SELECT Id, Status__c, Closed_Date__c 
                                             FROM Enquiry__c 
                                             ORDER BY Name];
        
        // Stale enquiry should be closed
        System.assertEquals('Closed', updatedEnquiries[0].Status__c, 
            'Stale enquiry should be closed');
        System.assertEquals(System.today(), updatedEnquiries[0].Closed_Date__c, 
            'Closed date should be set to today');
        
        // Recent enquiry should still be In Progress
        System.assertEquals('In Progress', updatedEnquiries[1].Status__c, 
            'Recent enquiry should remain In Progress');
        System.assertEquals(null, updatedEnquiries[1].Closed_Date__c, 
            'Recent enquiry should not have closed date');
        
        // Already closed enquiry should remain closed
        System.assertEquals('Closed', updatedEnquiries[2].Status__c, 
            'Closed enquiry should remain closed');
    }
    
    /**
     * Test batch with no stale enquiries
     */
    @isTest
    static void testBatchWithNoStaleEnquiries() {
        // Create only recent enquiries
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        
        for (Integer i = 0; i < 5; i++) {
            enquiries.add(new Enquiry__c(
                Name = 'Recent Enquiry ' + i,
                Status__c = 'In Progress',
                Enquiry_Date__c = System.today().addDays(-10),
                OwnerId = UserInfo.getUserId()
            ));
        }
        
        insert enquiries;
        
        Test.startTest();
        CloseStaleEnquiryBatch batch = new CloseStaleEnquiryBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Verify all enquiries remain In Progress
        List<Enquiry__c> updatedEnquiries = [SELECT Status__c FROM Enquiry__c];
        
        for (Enquiry__c enq : updatedEnquiries) {
            System.assertEquals('In Progress', enq.Status__c, 
                'All enquiries should remain In Progress');
        }
    }
    
    /**
     * Test batch with empty result set
     */
    @isTest
    static void testBatchWithEmptyEnquiries() {
        Test.startTest();
        CloseStaleEnquiryBatch batch = new CloseStaleEnquiryBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // No error should occur
        List<Enquiry__c> enquiries = [SELECT Id FROM Enquiry__c];
        System.assertEquals(0, enquiries.size(), 'No enquiries should exist');
    }
    
    /**
     * Test scheduler executes batch correctly
     */
    @isTest
    static void testScheduler() {
        // Create stale enquiry
        Enquiry__c enquiry = new Enquiry__c(
            Name = 'Stale Enquiry for Scheduler',
            Status__c = 'In Progress',
            Enquiry_Date__c = System.today().addDays(-35),
            OwnerId = UserInfo.getUserId()
        );
        insert enquiry;
        
        Test.startTest();
        
        // Schedule the job
        String jobId = System.schedule('Test Close Stale Enquiry', 
            '0 0 2 * * ?', 
            new CloseStaleEnquiryScheduler());
        
        // Verify job is scheduled
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered 
                         FROM CronTrigger 
                         WHERE Id = :jobId];
        System.assertNotEquals(null, ct, 'Scheduler should be created');
        System.assertEquals('0 0 2 * * ?', ct.CronExpression, 'Cron expression should match');
        
        Test.stopTest();
    }
    
    /**
     * Test batch processes exactly 30 days threshold correctly
     */
    @isTest
    static void testBatchAt30DayThreshold() {
        // Create enquiry exactly 30 days old
        Enquiry__c enquiry = new Enquiry__c(
            Name = 'Threshold Enquiry',
            Status__c = 'In Progress',
            Enquiry_Date__c = System.today().addDays(-30),
            OwnerId = UserInfo.getUserId()
        );
        insert enquiry;
        
        Test.startTest();
        CloseStaleEnquiryBatch batch = new CloseStaleEnquiryBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Enquiry at exactly 30 days should be closed (LAST_N_DAYS:30 includes today-30)
        Enquiry__c updatedEnquiry = [SELECT Status__c, Closed_Date__c 
                                     FROM Enquiry__c 
                                     WHERE Id = :enquiry.Id];
        
        System.assertEquals('Closed', updatedEnquiry.Status__c, 
            'Enquiry at 30 day threshold should be closed');
        System.assertEquals(System.today(), updatedEnquiry.Closed_Date__c, 
            'Closed date should be today');
    }
}
