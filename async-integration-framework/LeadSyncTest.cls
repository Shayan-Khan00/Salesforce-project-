/**
 * LeadSyncTest
 * Tests the batch + queueable pipeline with HTTP callout mocks,
 * covering both the success path and the failure/retry path.
 */
@isTest
private class LeadSyncTest {

    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(201);
            res.setBody('{"status":"created"}');
            return res;
        }
    }

    private class FailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"server error"}');
            return res;
        }
    }

    @testSetup
    static void setup() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 5; i++) {
            leads.add(new Lead(
                FirstName = 'Test',
                LastName = 'Lead ' + i,
                Email = 'lead' + i + '@example.com',
                Company = 'Example Co',
                Sync_Status__c = 'Pending'
            ));
        }
        insert leads;
    }

    @isTest
    static void testSuccessfulSync() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        Test.startTest();
        Database.executeBatch(new LeadSyncBatch(), 200);
        Test.stopTest();

        List<Lead> synced = [SELECT Id FROM Lead WHERE Sync_Status__c = 'Synced'];
        System.assertEquals(5, synced.size(), 'All leads should be marked Synced');
    }

    @isTest
    static void testFailedSyncLogsError() {
        Test.setMock(HttpCalloutMock.class, new FailureMock());
        Test.startTest();
        Database.executeBatch(new LeadSyncBatch(), 200);
        Test.stopTest();

        List<Lead> failed = [
            SELECT Id, Sync_Error__c FROM Lead WHERE Sync_Status__c = 'Failed'
        ];
        System.assertEquals(5, failed.size(), 'All leads should be marked Failed');
        System.assertNotEquals(null, failed[0].Sync_Error__c, 'Error should be logged');
    }

    @isTest
    static void testScheduler() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        Test.startTest();
        String jobId = System.schedule(
            'Test Nightly Lead Sync', '0 0 1 * * ?', new LeadSyncScheduler());
        Test.stopTest();
        System.assertNotEquals(null, jobId, 'Scheduled job should be created');
    }
}
