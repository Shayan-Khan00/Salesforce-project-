@isTest
private class LeadAlertHandlerTest {

    @isTest
    static void hotLeadCreatesTask() {
        Lead ld = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Rating = 'Hot',
            Status = 'New'
        );

        Test.startTest();
        insert ld;
        Test.stopTest();

        List<Task> tasks = [SELECT Id, Subject FROM Task WHERE WhoId = :ld.Id];
        System.assertEquals(1, tasks.size(), 'One follow-up Task should be created');
    }

    @isTest
    static void bulkInsertWorks() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            leads.add(new Lead(
                LastName = 'Lead ' + i,
                Company = 'Company ' + i,
                Rating = 'Hot',
                Status = 'New'
            ));
        }

        Test.startTest();
        insert leads;
        Test.stopTest();

        Integer taskCount = [SELECT COUNT() FROM Task];
        System.assertEquals(200, taskCount, 'Bulk insert should create 200 Tasks');
    }

    @isTest
    static void statusChangeDoesNotError() {
        Lead ld = new Lead(
            LastName = 'Status',
            Company = 'Status Company',
            Rating = 'Warm',
            Status = 'New'
        );
        insert ld;

        Test.startTest();
        ld.Status = 'Working - Contacted';
        update ld;
        Test.stopTest();

        Lead updated = [SELECT Status FROM Lead WHERE Id = :ld.Id];
        System.assertEquals('Working - Contacted', updated.Status);
    }
}
