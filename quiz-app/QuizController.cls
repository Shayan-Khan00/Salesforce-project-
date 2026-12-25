/**
 * QuizController
 * Returns quiz questions stored in Quiz_Question__c records so admins
 * can manage questions without code changes. The correct answer is
 * included for client-side scoring in this learning app; for a graded
 * exam it would stay server-side.
 */
public with sharing class QuizController {

    public class QuestionWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String question;
        @AuraEnabled public List<String> options;
        @AuraEnabled public String correctAnswer;
    }

    @AuraEnabled(cacheable=true)
    public static List<QuestionWrapper> getQuestions() {
        List<QuestionWrapper> result = new List<QuestionWrapper>();
        for (Quiz_Question__c q : [
            SELECT Id, Question__c, Option_A__c, Option_B__c,
                   Option_C__c, Option_D__c, Correct_Answer__c
            FROM Quiz_Question__c
            ORDER BY CreatedDate ASC
        ]) {
            QuestionWrapper w = new QuestionWrapper();
            w.id = q.Id;
            w.question = q.Question__c;
            w.options = new List<String>{
                q.Option_A__c, q.Option_B__c, q.Option_C__c, q.Option_D__c
            };
            w.correctAnswer = q.Correct_Answer__c;
            result.add(w);
        }
        return result;
    }
}
