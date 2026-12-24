@isTest
private class LeadRestServiceTest {

    private static void setupRequest(String jsonBody) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/leads';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void createsNewLead() {
        setupRequest('{"firstName":"Ali","lastName":"Raza","company":"Raza Traders",' +
            '"email":"ali@example.com","phone":"+92 300 1234567","source":"Website"}');

        Test.startTest();
        LeadRestService.LeadResponse res = LeadRestService.createLead();
        Test.stopTest();

        System.assertEquals(true, res.success);
        System.assertNotEquals(null, res.leadId);
    }

    @isTest
    static void duplicateEmailUpdatesExisting() {
        insert new Lead(
            LastName = 'Raza',
            Company = 'Raza Traders',
            Email = 'ali@example.com',
            Status = 'New'
        );

        setupRequest('{"lastName":"Raza","company":"Raza Traders",' +
            '"email":"ali@example.com","phone":"+92 311 9999999","source":"Website"}');

        Test.startTest();
        LeadRestService.LeadResponse res = LeadRestService.createLead();
        Test.stopTest();

        System.assertEquals(true, res.success);
        System.assertEquals('Existing Lead updated', res.message);
        System.assertEquals(1, [SELECT COUNT() FROM Lead WHERE Email = 'ali@example.com']);
    }

    @isTest
    static void validationErrorReturned() {
        setupRequest('{"lastName":"","company":"","email":"not-an-email"}');

        Test.startTest();
        LeadRestService.LeadResponse res = LeadRestService.createLead();
        Test.stopTest();

        System.assertEquals(false, res.success);
        System.assertEquals(400, RestContext.response.statusCode);
    }
}
