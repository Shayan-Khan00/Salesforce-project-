# Salesforce–HubSpot Integration with REST API & Deployment

## Problem
The company used HubSpot CRM for marketing and Salesforce Sales Cloud for sales. Account and Opportunity data had to be shared between the two systems, and leads from the website form were copied into Salesforce by hand, causing delays and duplicates.

## Solution
- `LeadRestService.cls` — Apex REST endpoint (`/services/apexrest/leads/*`) that:
  - Accepts a JSON POST from the website form.
  - Validates required fields (last name, company, email format).
  - De-duplicates by email: if a Lead with the same email exists, it updates it instead of creating a duplicate.
  - Returns a clear JSON response with the Lead Id or an error message.
- `LeadIntegrationService.cls` — outbound callout that sends qualified Lead, Account and Opportunity data to HubSpot CRM using a Named Credential, so both systems stay in sync.
- `LeadRestServiceTest.cls` — tests for create, duplicate handling and validation errors.

## Key concepts used
- Apex REST (`@RestResource`, `@HttpPost`)
- JSON serialization and deserialization
- Duplicate management with SOQL
- Named Credentials for secure callouts to HubSpot
- Two-way data sharing: HubSpot (marketing) ↔ Salesforce (sales) for Accounts and Opportunities
- Deployment with Salesforce CLI / change sets

## Example request
```http
POST /services/apexrest/leads
Content-Type: application/json
Authorization: Bearer <access_token>

{
  "firstName": "Ali",
  "lastName": "Raza",
  "company": "Raza Traders",
  "email": "ali@razatraders.example",
  "phone": "+92 300 1234567",
  "source": "Website"
}
```

## Example response
```json
{
  "success": true,
  "leadId": "00Qxxxxxxxxxxxx",
  "message": "Lead created successfully"
}
```

## Deployment
1. Deploy the Apex classes with Salesforce CLI: `sf project deploy start`
2. Create a Connected App for the website to authenticate with OAuth.
3. Run the test class and confirm coverage above 75% before production deployment.

## Architecture

```mermaid
flowchart LR
    A[Website lead form] -->|JSON POST| B[LeadRestService<br/>Apex REST]
    B --> C{Valid + not duplicate?}
    C -->|Yes| D[Lead created / updated<br/>in Salesforce]
    C -->|No| E[JSON error response]
    D --> F[LeadIntegrationService<br/>callout via Named Credential]
    F --> G[HubSpot CRM<br/>Account + Opportunity sync]
```

## Code structure

| File | Purpose |
| --- | --- |
| `LeadRestService.cls` | Apex REST endpoint: validation, de-duplication |
| `LeadIntegrationService.cls` | Outbound callout to HubSpot |
| `LeadRestServiceTest.cls` | Tests: create, duplicate, validation |
