global class LeadStatusBatch implements Database.Batchable<SObject>, Database.Stateful {
   
   global Integer totalUpdated = 0;
    global Database.QueryLocator start(Database.BatchableContext bc) {
    return Database.getQueryLocator(
        [SELECT Id, Status, Rating FROM Lead WHERE Rating = 'Warm']
    );
}
global void execute(Database.BatchableContext bc, List<Lead> scope) {
    for (Lead ld : scope) {
        ld.Status = 'Working';
        totalUpdated += scope.size();
    }
    update scope;
}
global void finish(Database.BatchableContext bc) {
    Exception_Log__c log = new Exception_Log__c();
    log.Total_Updated__c = totalUpdated;
    insert log;
    System.debug('Batch job completed: Warm Leads updated to Working.came'+ totalUpdated);
}
}