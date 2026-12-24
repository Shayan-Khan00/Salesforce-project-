/**
 * LeadIntegrationService
 * Outbound callout: sends a qualified Lead to an external system
 * through a Named Credential (no hard-coded URL or password).
 */
public with sharing class LeadIntegrationService {

    @future(callout=true)
    public static void sendQualifiedLead(Id leadId) {
        Lead ld = [
            SELECT Id, FirstName, LastName, Company, Email, Phone, Status
            FROM Lead WHERE Id = :leadId
            LIMIT 1
        ];

        Map<String, Object> payload = new Map<String, Object>{
            'firstName' => ld.FirstName,
            'lastName' => ld.LastName,
            'company' => ld.Company,
            'email' => ld.Email,
            'phone' => ld.Phone,
            'status' => ld.Status
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:External_Lead_System/leads');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));
        req.setTimeout(30000);

        try {
            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                System.debug('Lead sent successfully: ' + res.getBody());
            } else {
                System.debug('Callout failed: ' + res.getStatusCode() +
                    ' ' + res.getBody());
            }
        } catch (CalloutException e) {
            System.debug('Callout error: ' + e.getMessage());
        }
    }
}
