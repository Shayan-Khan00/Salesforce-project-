# ChatGPT + Salesforce Integration

A Lightning Web Component on the Salesforce home page that lets users ask
questions and get AI answers without leaving Salesforce. The component calls
an Apex controller, which sends the question to the ChatGPT (OpenAI) API
through a Named Credential and returns the answer to the page.

## What it does

1. User types a question in the **LWC chat box** on the home page.
2. The component calls **Apex** (`@AuraEnabled` method).
3. Apex sends a **REST callout** to the OpenAI Chat Completions API.
4. The answer comes back and is shown in the component, with a loading
   spinner while waiting and a friendly error message if the call fails.

## Architecture

```
Salesforce Home Page
    │
    ▼
chatGptAssistant (LWC)  ── question ──►  ChatGptController (Apex)
    ▲                                        │
    │                                        ▼  REST callout (Named Credential)
    └────────────── answer ──────────  OpenAI ChatGPT API
```

## Key concepts used

- Lightning Web Component with reactive state and loading/error handling
- Apex `@AuraEnabled` controller called imperatively from LWC
- REST API callout with JSON request/response parsing
- **Named Credential** for the API key — no secret stored in code
- Test class with HTTP callout mock

## Files

| File | Purpose |
| --- | --- |
| `ChatGptController.cls` | Apex callout to the ChatGPT API |
| `ChatGptControllerTest.cls` | Tests with callout mock |
| `chatGptAssistant.js` | LWC controller |
| `chatGptAssistant.html` | LWC template |

## Setup

1. Create a Named Credential named `OpenAI` pointing to
   `https://api.openai.com` with your API key in the Authorization header.
2. Deploy the Apex class and LWC.
3. Add the `chatGptAssistant` component to the Home page in Lightning App Builder.

## Deployment

1. Create a Named Credential named `OpenAI` for `https://api.openai.com` with the API key in the Authorization header.
2. Deploy with Salesforce CLI: `sf project deploy start`
3. Run `ChatGptControllerTest` (callout mock) before production.
4. Add `chatGptAssistant` to the Home page in Lightning App Builder.
