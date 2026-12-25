/**
 * QuizControllerTest
 */
@isTest
private class QuizControllerTest {

    @testSetup
    static void setup() {
        insert new List<Quiz_Question__c>{
            new Quiz_Question__c(
                Question__c = 'What does SOQL stand for?',
                Option_A__c = 'Salesforce Object Query Language',
                Option_B__c = 'Simple Object Query Language',
                Option_C__c = 'Salesforce Online Query Language',
                Option_D__c = 'Standard Object Query Language',
                Correct_Answer__c = 'Salesforce Object Query Language'
            ),
            new Quiz_Question__c(
                Question__c = 'Which component framework is recommended today?',
                Option_A__c = 'Visualforce',
                Option_B__c = 'Aura',
                Option_C__c = 'Lightning Web Components',
                Option_D__c = 'S-Controls',
                Correct_Answer__c = 'Lightning Web Components'
            )
        };
    }

    @isTest
    static void testGetQuestions() {
        Test.startTest();
        List<QuizController.QuestionWrapper> questions =
            QuizController.getQuestions();
        Test.stopTest();

        System.assertEquals(2, questions.size());
        System.assertEquals(4, questions[0].options.size());
        System.assertNotEquals(null, questions[0].correctAnswer);
    }
}
