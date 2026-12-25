/**
 * ChatGptControllerTest
 * Tests the ChatGPT callout with an HTTP mock — no real API call is made.
 */
@isTest
private class ChatGptControllerTest {

    private class ChatGptMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"choices":[{"message":{"role":"assistant",'
                + '"content":"Hello from ChatGPT"}}]}');
            return res;
        }
    }

    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"server error"}');
            return res;
        }
    }

    @isTest
    static void testAskChatGptSuccess() {
        Test.setMock(HttpCalloutMock.class, new ChatGptMock());
        Test.startTest();
        String answer = ChatGptController.askChatGpt('What is Salesforce?');
        Test.stopTest();
        System.assertEquals('Hello from ChatGPT', answer);
    }

    @isTest
    static void testAskChatGptError() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());
        Test.startTest();
        try {
            ChatGptController.askChatGpt('What is Salesforce?');
            System.assert(false, 'Expected an AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('error'));
        }
        Test.stopTest();
    }

    @isTest
    static void testBlankQuestion() {
        try {
            ChatGptController.askChatGpt('');
            System.assert(false, 'Expected an AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('question'));
        }
    }
}
