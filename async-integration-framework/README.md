# Async Integration Framework — BulkSync Engine

**BulkSync Engine** is an advanced Salesforce application showing how large-volume lead data is processed
safely in the background and synced with an external system — without hitting
governor limits and without losing records when an API call fails.

## What it does

1. **Batch Apex** scans leads in chunks of 200, so thousands of records can be
   processed in one job.
2. Each chunk is handed to a **Queueable** job that makes the REST API callout
   to the external system.
3. Failed callouts are **retried automatically** (up to 3 attempts) with the
   error logged on the record.
4. A **Schedulable** class runs the whole pipeline every night.
5. Every class has **test coverage** with HTTP callout mocks, so the code can
   be deployed to production safely.

## Architecture

```
Lead records
    │
    ▼
LeadSyncBatch (Batch Apex, 200 records per chunk)
    │
    ▼
LeadSyncQueueable (Queueable + AllowsCallouts, retry logic)
    │
    ▼
External REST API  ──►  success: Lead marked Synced
                   └─►  failure: error logged, retried up to 3 times

LeadSyncScheduler (Schedulable) ──► runs LeadSyncBatch nightly
```

## Key concepts used

- Batch Apex (`Database.Batchable`) for large data volumes
- Queueable Apex (`Queueable`, `Database.AllowsCallouts`) for callouts
- Retry pattern with attempt counter stored on the record
- Schedulable Apex for nightly automation
- Bulkified SOQL/DML — no queries or DML inside loops
- HTTP callout mocks (`HttpCalloutMock`) in test classes
- Custom Metadata–ready configuration (endpoint kept in one place)

## Files

| File | Purpose |
| --- | --- |
| `LeadSyncBatch.cls` | Batch job that finds leads needing sync |
| `LeadSyncQueueable.cls` | Callout job with retry logic |
| `LeadSyncScheduler.cls` | Nightly scheduler |
| `LeadSyncTest.cls` | Tests with callout mocks |

## Deployment

1. Create the custom fields on Lead: `Sync_Status__c`, `Sync_Attempts__c`, `Sync_Error__c`.
2. Create a Named Credential for the external system endpoint.
3. Deploy with Salesforce CLI: `sf project deploy start`
4. Run `LeadSyncTest` (callout mocks) and confirm coverage.
5. Schedule nightly: `System.schedule('Nightly Lead Sync', '0 0 1 * * ?', new LeadSyncScheduler());`
