public with sharing class LeadNotificationService {
    @future
    public static void sendWelcomeEmail(String leadEmail) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new String[] { leadEmail });
        email.setSubject('Welcome to SparkNest!');
        email.setPlainTextBody('Hi, thank you for your interest in SparkNest. Our team will reach out shortly!');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
    }
}