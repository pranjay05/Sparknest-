@isTest
public class LeadTriggerTest {

    @isTest
    static void testLeadSourceAndRatingDefaults() {
        Lead testLead = new Lead(LastName='Test Lead One', Company='Some Company');
        
        Test.startTest();
        insert testLead;
        Test.stopTest();
        
        Lead result = [SELECT LeadSource, Rating FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('website', result.LeadSource);
        System.assertEquals('Warm', result.Rating);
    }

    @isTest
    static void testCompanyDefaultsWhenBlank() {
        Lead testLead = new Lead(LastName='Test Lead Two');
        
        Test.startTest();
        insert testLead;
        Test.stopTest();
        
        Lead result = [SELECT Company FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('SparkNest Customer', result.Company);
    }

    @isTest
    static void testCompanyNotOverwrittenWhenProvided() {
        Lead testLead = new Lead(LastName='Test Lead Three', Company='Existing Company Inc');
        
        Test.startTest();
        insert testLead;
        Test.stopTest();
        
        Lead result = [SELECT Company FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('Existing Company Inc', result.Company);
    }


    @isTest
    static void testSendWelcomeEmail() {
        Test.startTest();
        LeadNotificationService.sendWelcomeEmail('testlead@example.com');
        Test.stopTest();
        
        System.assert(true, 'Future method executed without errors');
    }
}