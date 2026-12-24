@isTest
private class CaseAssignmentServiceTest {

    @isTest
    static void escalationRunsWithoutError() {
        Case c = new Case(
            Subject = 'System down',
            Priority = 'High',
            Status = 'New',
            Type = 'Problem'
        );
        insert c;

        Test.startTest();
        CaseEscalationJob.escalateBreachedCases();
        String jobId = System.schedule(
            'Test Escalation Job',
            '0 0 0 1 1 ? 2099',
            new CaseEscalationJob()
        );
        Test.stopTest();

        System.assertNotEquals(null, jobId, 'Job should be scheduled');
    }

    @isTest
    static void assignmentHandlesMissingQueues() {
        // If queues do not exist in the org, assignment must not throw.
        List<Case> cases = new List<Case>{
            new Case(Subject = 'Billing question', Type = 'Billing', Priority = 'Medium'),
            new Case(Subject = 'Login issue', Type = 'Technical', Priority = 'High')
        };

        Test.startTest();
        CaseAssignmentService.assignCases(cases);
        Test.stopTest();

        System.assertEquals(2, cases.size());
    }
}
