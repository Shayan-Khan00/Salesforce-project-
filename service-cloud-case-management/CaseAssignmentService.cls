/**
 * CaseAssignmentService
 * Routes new Cases to the correct support queue by Type and Priority.
 */
public with sharing class CaseAssignmentService {

    public static void assignCases(List<Case> cases) {
        Map<String, Id> queueIds = getQueueIds();
        if (queueIds.isEmpty()) {
            return;
        }

        for (Case c : cases) {
            String queueName = routeFor(c);
            if (queueIds.containsKey(queueName)) {
                c.OwnerId = queueIds.get(queueName);
            }
        }
    }

    private static String routeFor(Case c) {
        if (c.Priority == 'High' && c.Type == 'Problem') {
            return 'Technical Support';
        }
        if (c.Type == 'Billing' || c.Reason == 'Billing') {
            return 'Billing Support';
        }
        if (c.Type == 'Technical' || c.Type == 'Problem') {
            return 'Technical Support';
        }
        return 'General Support';
    }

    private static Map<String, Id> getQueueIds() {
        Map<String, Id> queueIds = new Map<String, Id>();
        for (Group g : [
            SELECT Id, Name FROM Group
            WHERE Type = 'Queue'
            AND Name IN ('Technical Support', 'Billing Support', 'General Support')
        ]) {
            queueIds.put(g.Name, g.Id);
        }
        return queueIds;
    }
}
