# Lead Alert & Email Automation

## Problem
New Leads were sitting unnoticed. Owners wanted an instant alert for high-value Leads and an automatic follow-up reminder.

## Solution
- `LeadTrigger.trigger` — thin trigger that only calls the handler (trigger best practice).
- `LeadAlertHandler.cls` — bulk-safe handler that:
  - Sends a formatted email alert to the Lead owner when a Lead with a high rating is created.
  - Creates a follow-up Task due the next business day.
  - Sends another alert when a Lead status changes to **Working – Contacted** or **Qualified**.
- `LeadAlertHandlerTest.cls` — test class covering insert, status change and bulk insert of 200 Leads.

## Key concepts used
- Trigger handler pattern (one trigger per object, logic in handler class)
- Bulkification: no SOQL or DML inside loops
- `Messaging.SingleEmailMessage` with HTML body
- Recursion guard with a static Boolean
- Test data creation and assertions

## How to deploy
1. Deploy the trigger, handler and test class.
2. Run the test class and confirm coverage above 75%.
3. Create a test Lead with Rating = Hot to see the alert email and Task.
