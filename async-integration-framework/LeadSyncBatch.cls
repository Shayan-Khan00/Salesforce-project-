/**
 * LeadSyncBatch
 * Finds leads that still need to be synced to the external system and
 * processes them in chunks of 200, so large data volumes never hit
 * governor limits. Each chunk is passed to a Queueable job that makes
 * the actual API callout.
 */
public class LeadSyncBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Integer totalProcessed = 0;
    private Integer totalFailed = 0;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, FirstName, LastName, Email, Company, Status,
                   Sync_Status__c, Sync_Attempts__c
            FROM Lead
            WHERE Sync_Status__c != 'Synced'
              AND Email != null
              AND IsConverted = false
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Lead> scope) {
        totalProcessed += scope.size();
        // Hand the chunk to a Queueable job: callouts are not allowed
        // directly after DML, and Queueable gives us retry control.
        System.enqueueJob(new LeadSyncQueueable(scope));
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('LeadSyncBatch finished. Processed: ' + totalProcessed);
        // In production this is where a summary email to the admin goes.
    }
}
