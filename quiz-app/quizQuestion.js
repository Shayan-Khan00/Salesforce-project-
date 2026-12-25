import { LightningElement, api } from 'lwc';

/**
 * quizQuestion — displays one quiz question with its number and progress.
 * Child component: receives data from the parent quizApp component.
 */
export default class QuizQuestion extends LightningElement {
    @api question;
    @api questionNumber;
    @api totalQuestions;

    get progress() {
        if (!this.totalQuestions) return 0;
        return Math.round((this.questionNumber / this.totalQuestions) * 100);
    }
}
