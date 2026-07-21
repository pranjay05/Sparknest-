global class CloseStaleEnquiryScheduler implements Schedulable {
 
    global void execute(SchedulableContext sc) {
 
        Database.executeBatch(

            new CloseStaleEnquiryBatch(),

            200

        );
 
    }

}
