import { LightningElement, api } from 'lwc';

/**
 * quizResult — shows the final score and a review of every answer:
 * the question, the user's answer, and the correct answer.
 */
export default class QuizResult extends LightningElement {
    @api questions = [];
    @api selectedAnswers = {};

    get score() {
        return this.questions.filter(
            (q) => this.selectedAnswers[q.id] === q.correctAnswer
        ).length;
    }

    get totalQuestions() {
        return this.questions.length;
    }

    get review() {
        return this.questions.map((q) => {
            const userAnswer = this.selectedAnswers[q.id] || 'Not answered';
            const isCorrect = userAnswer === q.correctAnswer;
            return {
                id: q.id,
                question: q.question,
                userAnswer,
                correctAnswer: q.correctAnswer,
                isCorrect,
                cssClass: isCorrect
                    ? 'slds-text-color_success'
                    : 'slds-text-color_error'
            };
        });
    }

    handleRestart() {
        this.dispatchEvent(new CustomEvent('restart'));
    }
}
