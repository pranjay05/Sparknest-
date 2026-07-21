trigger EnquiryTrigger on Enquiry__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) {

    if (Trigger.isBefore) {

        if (Trigger.isInsert) {

            EnquiryTriggerHandler.beforeInsert(Trigger.new);

        }

        if (Trigger.isUpdate) {

            EnquiryTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);

        }

    }

    if (Trigger.isAfter) {

        if (Trigger.isInsert) {

            EnquiryTriggerHandler.afterInsert(Trigger.new);

        }

    }

}
