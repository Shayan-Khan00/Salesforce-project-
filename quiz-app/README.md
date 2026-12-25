# Quiz App — Salesforce

A quiz application built on Salesforce with Lightning Web Components and Apex.
Users answer multiple-choice questions one by one, see their progress, and get
their final score at the end. Questions are stored in Salesforce records, so
an admin can add or change questions without touching code.

## What it does

1. Loads questions from the **Quiz_Question__c** custom object through Apex.
2. Shows one question at a time with four options in an **LWC**.
3. Tracks selected answers, moves with Next/Previous, and shows a progress bar.
4. On submit, calculates the **score** and shows correct/incorrect review.

## Architecture

```
Quiz_Question__c records (admin-managed questions)
        │
        ▼
QuizController (Apex, @AuraEnabled, cacheable)
        │
        ▼
quizApp (LWC) ── question → options → next → submit → score + review
```

## Key concepts used

- LWC parent/child components: data down with `@api`, events up with `CustomEvent`
- LWC reactive state, conditional rendering, progress indicator
- Apex `@AuraEnabled(cacheable=true)` with wire service data loading
- Custom object data model (question, options, correct answer)
- Client-side scoring with answer review
- Test class for the Apex controller

## Files

| File | Purpose |
| --- | --- |
| `QuizController.cls` | Apex: returns quiz questions |
| `QuizControllerTest.cls` | Tests |
| `quizApp.js` / `quizApp.html` | Parent LWC: navigation and state |
| `quizQuestion.js` / `.html` | Child component: question + progress bar |
| `quizOptions.js` / `.html` | Child component: answer options, sends selection up by event |
| `quizResult.js` / `.html` | Child component: final score + answer review |

## Deployment

1. Create the `Quiz_Question__c` custom object with fields: `Question__c`, `Option_A__c`–`Option_D__c`, `Correct_Answer__c`.
2. Add question records.
3. Deploy with Salesforce CLI: `sf project deploy start`
4. Run `QuizControllerTest`, then add `quizApp` to a Lightning page.
