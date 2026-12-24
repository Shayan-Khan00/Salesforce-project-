# Service Cloud Case Management & Support Automation

## Problem
Support Cases were assigned manually and high-priority Cases sometimes waited too long. Team leads wanted automatic routing and SLA escalation.

## Solution
- `CaseAssignmentService.cls` — assigns new Cases to the right queue based on Case Type and Priority.
- `CaseEscalationJob.cls` — Scheduled Apex job that runs every hour, finds high-priority Cases open for more than 4 hours, raises their priority flag and emails the support team lead.
- `CaseAssignmentServiceTest.cls` — tests for routing and escalation logic.

## Key concepts used
- Service Cloud: Cases, Queues, Assignment Rules
- Scheduled Apex (`Schedulable` interface)
- SOQL with date/time filters for SLA checks
- Email alerts to team leads
- Bulk-safe design

## How to deploy
1. Create queues: **Technical Support**, **Billing Support**, **General Support**.
2. Deploy the Apex classes.
3. Schedule the escalation job from Setup → Apex Classes → Schedule Apex, or run:
   `System.schedule('Case Escalation Hourly', '0 0 * * * ?', new CaseEscalationJob());`
