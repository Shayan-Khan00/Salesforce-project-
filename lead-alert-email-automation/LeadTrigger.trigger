trigger LeadTrigger on Lead (after insert, after update) {
    if (Trigger.isAfter && Trigger.isInsert) {
        LeadAlertHandler.handleAfterInsert(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        LeadAlertHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}
