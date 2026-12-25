# Sales Dashboard & Deal Board

## Problem
Sales managers had to open several reports to see pipeline health. They wanted one screen with totals, win rate and deals grouped by stage.

## Solution
- `SalesDashboardController.cls` — Apex controller with aggregate SOQL queries for total pipeline, closed-won amount, win rate and deals grouped by stage.
- `dealBoard` LWC — parent component that calls Apex, shows summary cards and passes stage data to child `dealStageColumn` components (parent-to-child communication with `@api` properties).
- Child components raise a custom event when a deal is clicked, so the parent can navigate to the record (child-to-parent communication).

## Key concepts used
- Aggregate SOQL (`SUM`, `COUNT`, `GROUP BY`)
- `@AuraEnabled(cacheable=true)` for LWC data calls
- Wrapper classes to send structured data to LWC
- Parent-to-child (`@api`) and child-to-parent (custom events) communication
- Lightning navigation service

## How to deploy
1. Deploy the Apex class and LWC components with Salesforce CLI or a change set.
2. Add the `dealBoard` component to a Lightning App Page.
3. Assign the page to the Sales app.

## Architecture

```mermaid
flowchart LR
    A[Opportunity records] --> B[SalesDashboardController<br/>aggregate SOQL]
    B --> C[dealBoard LWC<br/>parent component]
    C --> D[Deal cards<br/>child components]
```

## Code structure

| File | Purpose |
| --- | --- |
| `SalesDashboardController.cls` | Apex controller: pipeline totals, win rate, deals by stage |
| `dealBoard.js` / `dealBoard.html` | LWC dashboard and deal board |
| `SalesDashboardControllerTest.cls` | Test class |

## Deployment

1. Deploy with Salesforce CLI: `sf project deploy start`
2. Add the `dealBoard` component to a Lightning App/Home page in Lightning App Builder.
3. Make sure users have access to Opportunity records and the Apex class.
