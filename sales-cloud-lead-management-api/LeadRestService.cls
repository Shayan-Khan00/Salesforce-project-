/**
 * LeadRestService
 * REST endpoint that receives Leads from the website form,
 * validates them, de-duplicates by email and returns JSON.
 */
@RestResource(urlMapping='/leads/*')
global with sharing class LeadRestService {

    global class LeadRequest {
        public String firstName;
        public String lastName;
        public String company;
        public String email;
        public String phone;
        public String source;
    }

    global class LeadResponse {
        public Boolean success;
        public String leadId;
        public String message;

        public LeadResponse(Boolean success, String leadId, String message) {
            this.success = success;
            this.leadId = leadId;
            this.message = message;
        }
    }

    @HttpPost
    global static LeadResponse createLead() {
        RestRequest req = RestContext.request;
        LeadRequest input;

        try {
            input = (LeadRequest) JSON.deserialize(
                req.requestBody.toString(), LeadRequest.class);
        } catch (Exception e) {
            RestContext.response.statusCode = 400;
            return new LeadResponse(false, null, 'Invalid JSON: ' + e.getMessage());
        }

        String validationError = validate(input);
        if (validationError != null) {
            RestContext.response.statusCode = 400;
            return new LeadResponse(false, null, validationError);
        }

        // De-duplicate by email
        List<Lead> existing = [
            SELECT Id, Status FROM Lead
            WHERE Email = :input.email AND IsConverted = false
            LIMIT 1
        ];

        if (!existing.isEmpty()) {
            Lead dup = existing[0];
            dup.Phone = input.phone;
            dup.LeadSource = input.source;
            update dup;
            return new LeadResponse(true, dup.Id, 'Existing Lead updated');
        }

        Lead newLead = new Lead(
            FirstName = input.firstName,
            LastName = input.lastName,
            Company = input.company,
            Email = input.email,
            Phone = input.phone,
            LeadSource = input.source,
            Status = 'New',
            Rating = 'Warm'
        );
        insert newLead;

        RestContext.response.statusCode = 201;
        return new LeadResponse(true, newLead.Id, 'Lead created successfully');
    }

    private static String validate(LeadRequest input) {
        if (String.isBlank(input.lastName)) {
            return 'Last name is required';
        }
        if (String.isBlank(input.company)) {
            return 'Company is required';
        }
        if (String.isBlank(input.email) || !input.email.contains('@')) {
            return 'A valid email is required';
        }
        return null;
    }
}
