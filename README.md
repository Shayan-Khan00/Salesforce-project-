# Salesforce Projects — Shayan Khan

Salesforce Developer portfolio with seven end-to-end projects built with Apex, Lightning Web Components (LWC), Flows, Service Cloud and REST API integration.

**Certification:** Salesforce Certified AI Associate
**LinkedIn:** https://www.linkedin.com/in/shayan-khan-yousafzai-b63409384

## Projects

### 1. [Sales Dashboard & Deal Board](sales-dashboard-deal-board/)
A Lightning dashboard that shows pipeline totals, win rate and a drag-style deal board grouped by Opportunity stage. Built with an Apex controller using aggregate SOQL and an LWC front end with parent-to-child data flow.

**Tech:** Apex, SOQL, LWC, Lightning Data Service

### 2. [Lead Alert & Email Automation](lead-alert-email-automation/)
Automatic alerts when a high-value Lead is created or its status changes. A trigger handler sends a formatted email to the owner and creates a follow-up Task, with bulk-safe logic and full test coverage.

**Tech:** Apex Triggers, Email Services, Tasks, Test Classes

### 3. [Service Cloud Case Management & Support Automation](service-cloud-case-management/)
Case routing and escalation automation for a support team: priority-based assignment, SLA breach checks with a scheduled Apex job, and automatic escalation emails to team leads.

**Tech:** Service Cloud, Apex, Scheduled Apex, Assignment Rules

### 4. [Salesforce–HubSpot Integration with REST API & Deployment](sales-cloud-lead-management-api/)
Salesforce connected with HubSpot CRM: Account and Opportunity data shared between the two systems, plus a REST API that receives Leads from the website form, validates and de-duplicates them, assigns an owner and returns a JSON response. Includes an outbound callout service to HubSpot and deployment notes.

**Tech:** Apex REST, JSON, Callouts, Change Sets / SFDX deployment

### 5. [Async Integration Framework — BulkSync Engine](async-integration-framework/)
BulkSync Engine: large-volume lead sync that runs safely in the background: Batch Apex processes records in chunks, a Queueable job makes the REST API callout with automatic retries and error logging, and a scheduler runs the pipeline nightly. Full test coverage with HTTP callout mocks.

**Tech:** Batch Apex, Queueable Apex, Schedulable Apex, REST API, Callout Mocks

### 6. [ChatGPT + Salesforce Integration](chatgpt-salesforce-integration/)
An AI assistant inside Salesforce: a Lightning Web Component on the home page where users type a question and get a ChatGPT answer without leaving Salesforce. Apex makes the REST callout to the OpenAI API through a Named Credential, with loading and error handling in the component and test coverage with callout mocks.

**Tech:** LWC, Apex, REST API, Named Credentials, OpenAI ChatGPT API

### 7. [Quiz App](quiz-app/)
A quiz application on Salesforce: questions stored in custom object records, shown one by one in a Lightning Web Component with progress bar and Next/Previous navigation, final score calculated on submit. Apex controller with wire-service data loading and test coverage.

**Tech:** LWC, Apex, SOQL, Custom Objects

## Skills

- **Development:** Apex, SOQL, SOSL, Triggers, Batch Apex, Scheduled Apex, Test Classes
- **Front end:** Lightning Web Components, Aura basics, HTML, CSS, JavaScript
- **Admin:** Flows, Validation Rules, Approval Processes, Profiles, Permission Sets, Reports & Dashboards
- **Clouds:** Sales Cloud, Service Cloud
- **Integration:** REST API, JSON, Named Credentials
- **Tools:** VS Code, Salesforce CLI, Git, GitHub, Data Loader, Workbench
