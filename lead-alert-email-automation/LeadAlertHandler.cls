/**
 * LeadAlertHandler
 * Sends email alerts and creates follow-up Tasks for important Leads.
 * Bulk-safe: all SOQL and DML happen outside loops.
 */
public with sharing class LeadAlertHandler {

    private static Boolean alreadyRan = false;

    public static void handleAfterInsert(List<Lead> newLeads) {
        if (alreadyRan) {
            return;
        }
        alreadyRan = true;

        List<Lead> hotLeads = new List<Lead>();
        for (Lead ld : newLeads) {
            if (ld.Rating == 'Hot') {
                hotLeads.add(ld);
            }
        }

        if (!hotLeads.isEmpty()) {
            sendOwnerAlerts(hotLeads, 'New Hot Lead Assigned');
            createFollowUpTasks(hotLeads);
        }
    }

    public static void handleAfterUpdate(List<Lead> newLeads, Map<Id, Lead> oldMap) {
        List<Lead> statusChanged = new List<Lead>();
        for (Lead ld : newLeads) {
            Lead oldLead = oldMap.get(ld.Id);
            if (ld.Status != oldLead.Status &&
                (ld.Status == 'Working - Contacted' || ld.Status == 'Qualified')) {
                statusChanged.add(ld);
            }
        }

        if (!statusChanged.isEmpty()) {
            sendOwnerAlerts(statusChanged, 'Lead Status Updated');
        }
    }

    private static void sendOwnerAlerts(List<Lead> leads, String subject) {
        Set<Id> ownerIds = new Set<Id>();
        for (Lead ld : leads) {
            ownerIds.add(ld.OwnerId);
        }

        Map<Id, User> owners = new Map<Id, User>([
            SELECT Id, Name, Email FROM User WHERE Id IN :ownerIds
        ]);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();

        for (Lead ld : leads) {
            User owner = owners.get(ld.OwnerId);
            if (owner == null || String.isBlank(owner.Email)) {
                continue;
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new List<String>{ owner.Email });
            mail.setSubject(subject + ': ' + ld.Company);
            mail.setHtmlBody(
                '<p>Assalam-o-Alaikum ' + owner.Name + ',</p>' +
                '<p>A Lead needs your attention:</p>' +
                '<ul>' +
                '<li><b>Name:</b> ' + ld.FirstName + ' ' + ld.LastName + '</li>' +
                '<li><b>Company:</b> ' + ld.Company + '</li>' +
                '<li><b>Status:</b> ' + ld.Status + '</li>' +
                '<li><b>Rating:</b> ' + ld.Rating + '</li>' +
                '</ul>' +
                '<p><a href="' + baseUrl + '/' + ld.Id + '">Open Lead in Salesforce</a></p>'
            );
            emails.add(mail);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    private static void createFollowUpTasks(List<Lead> leads) {
        List<Task> tasks = new List<Task>();
        for (Lead ld : leads) {
            tasks.add(new Task(
                Subject = 'Follow up with ' + ld.Company,
                WhoId = ld.Id,
                OwnerId = ld.OwnerId,
                ActivityDate = Date.today().addDays(1),
                Priority = 'High',
                Status = 'Not Started',
                Description = 'Hot Lead created. Please call within one business day.'
            ));
        }
        insert tasks;
    }
}
