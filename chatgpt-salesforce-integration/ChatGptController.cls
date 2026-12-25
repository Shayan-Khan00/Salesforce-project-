/**
 * ChatGptController
 * Sends a user question from the Lightning home page component to the
 * ChatGPT (OpenAI) API and returns the answer text.
 * The API key lives in the "OpenAI" Named Credential — never in code.
 */
public with sharing class ChatGptController {

    private static final String ENDPOINT =
        'callout:OpenAI/v1/chat/completions';
    private static final String MODEL = 'gpt-4o-mini';

    @AuraEnabled
    public static String askChatGpt(String question) {
        if (String.isBlank(question)) {
            throw new AuraHandledException('Please type a question first.');
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint(ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(60000);
        req.setBody(JSON.serialize(new Map<String, Object>{
            'model' => MODEL,
            'messages' => new List<Object>{
                new Map<String, Object>{
                    'role' => 'system',
                    'content' => 'You are a helpful assistant inside Salesforce. Answer briefly and clearly.'
                },
                new Map<String, Object>{
                    'role' => 'user',
                    'content' => question
                }
            }
        }));

        try {
            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() != 200) {
                throw new AuraHandledException(
                    'ChatGPT returned an error (HTTP ' + res.getStatusCode() + '). Please try again.');
            }
            Map<String, Object> body =
                (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> choices = (List<Object>) body.get('choices');
            Map<String, Object> first = (Map<String, Object>) choices[0];
            Map<String, Object> message = (Map<String, Object>) first.get('message');
            return (String) message.get('content');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Could not reach ChatGPT: ' + e.getMessage());
        }
    }
}
