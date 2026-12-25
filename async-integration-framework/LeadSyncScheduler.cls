/**
 * LeadSyncScheduler
 * Runs the lead sync pipeline every night.
 * Schedule it once from Anonymous Apex:
 *   System.schedule('Nightly Lead Sync', '0 0 1 * * ?', new LeadSyncScheduler());
 * (runs daily at 1:00 AM)
 */
public class LeadSyncScheduler implements Schedulable {

    public void execute(SchedulableContext context) {
        Database.executeBatch(new LeadSyncBatch(), 200);
    }
}
