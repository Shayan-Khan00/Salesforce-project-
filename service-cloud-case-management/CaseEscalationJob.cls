/**
 * CaseEscalationJob
 * Scheduled Apex: escalates high-priority Cases open longer than the SLA.
 * Schedule hourly:
 * System.schedule('Case Escalation Hourly', '0 0 * * * ?', new CaseEscalationJob());
 */
public with sharing class CaseEscalationJob implements Schedulable {

    private static final Integer SLA_HOURS = 4;

    public void execute(SchedulableContext ctx) {
        escalateBreachedCases();
    }

    public static void escalateBreachedCases() {
        Datetime slaLimit = Datetime.now().addHours(-SLA_HOURS);

        List<Case> breached = [
            SELECT Id, CaseNumber, Subject, Priority, Status, OwnerId, CreatedDate
            FROM Case
            WHERE Priority = 'High'
            AND IsClosed = false
            AND CreatedDate < :slaLimit
            LIMIT 200
        ];

        if (breached.isEmpty()) {
            return;
        }

        for (Case c : breached) {
            c.Description = (c.Description == null ? '' : c.Description + '\n') +
                '[Escalated ' + Datetime.now().format() + '] SLA of ' +
                SLA_HOURS + ' hours breached.';
        }
        update breached;

        sendEscalationEmail(breached);
    }

    private static void sendEscalationEmail(List<Case> cases) {
        List<User> leads = [
            SELECT Email FROM User
            WHERE Profile.Name = 'System Administrator'
            AND IsActive = true
            LIMIT 5
        ];
        if (leads.isEmpty()) {
            return;
        }

        List<String> addresses = new List<String>();
        for (User u : leads) {
            addresses.add(u.Email);
        }

        String body = '<p>The following high-priority Cases have breached the ' +
            SLA_HOURS + '-hour SLA:</p><ul>';
        for (Case c : cases) {
            body += '<li>Case ' + c.CaseNumber + ' — ' + c.Subject +
                ' (Status: ' + c.Status + ')</li>';
        }
        body += '</ul><p>Please review and assign immediately.</p>';

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(addresses);
        mail.setSubject('SLA Escalation: ' + cases.size() + ' Case(s) breached');
        mail.setHtmlBody(body);
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
    }
}
