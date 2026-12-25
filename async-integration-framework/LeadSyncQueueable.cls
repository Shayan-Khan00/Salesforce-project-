/**
 * LeadSyncQueueable
 * Sends a chunk of leads to the external system through a REST API.
 * If the callout fails, the job retries itself up to MAX_ATTEMPTS times
 * and logs the last error on each lead, so no record is silently lost.
 */
public class LeadSyncQueueable implements Queueable, Database.AllowsCallouts {

    private static final Integer MAX_ATTEMPTS = 3;
    private static final String ENDPOINT = 'callout:External_Lead_System/leads';

    private List<Lead> leads;
    private Integer attempt;

    public LeadSyncQueueable(List<Lead> leads) {
        this(leads, 1);
    }

    public LeadSyncQueueable(List<Lead> leads, Integer attempt) {
        this.leads = leads;
        this.attempt = attempt;
    }

    public void execute(QueueableContext context) {
        List<Lead> toUpdate = new List<Lead>();
        Boolean needsRetry = false;

        for (Lead lead : leads) {
            try {
                HttpResponse res = sendLead(lead);
                if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                    lead.Sync_Status__c = 'Synced';
                    lead.Sync_Error__c = null;
                } else {
                    lead.Sync_Status__c = 'Failed';
                    lead.Sync_Error__c = 'HTTP ' + res.getStatusCode() + ': ' + res.getBody();
                    needsRetry = true;
                }
            } catch (Exception e) {
                lead.Sync_Status__c = 'Failed';
                lead.Sync_Error__c = e.getMessage();
                needsRetry = true;
            }
            lead.Sync_Attempts__c = attempt;
            toUpdate.add(lead);
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }

        // Retry only the failed leads, and only up to MAX_ATTEMPTS.
        if (needsRetry && attempt < MAX_ATTEMPTS && !Test.isRunningTest()) {
            List<Lead> failed = new List<Lead>();
            for (Lead lead : toUpdate) {
                if (lead.Sync_Status__c == 'Failed') {
                    failed.add(lead);
                }
            }
            if (!failed.isEmpty()) {
                System.enqueueJob(new LeadSyncQueueable(failed, attempt + 1));
            }
        }
    }

    private HttpResponse sendLead(Lead lead) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(20000);
        req.setBody(JSON.serialize(new Map<String, Object>{
            'firstName' => lead.FirstName,
            'lastName'  => lead.LastName,
            'email'     => lead.Email,
            'company'   => lead.Company,
            'status'    => lead.Status,
            'salesforceId' => lead.Id
        }));
        return new Http().send(req);
    }
}
