import { LightningElement, wire } from 'lwc';
import getQuestions from '@salesforce/apex/QuizController.getQuestions';

export default class QuizApp extends LightningElement {
    questions = [];
    currentIndex = 0;
    selectedAnswers = {};
    showResult = false;
    error = '';

    @wire(getQuestions)
    wiredQuestions({ data, error }) {
        if (data) {
            this.questions = data;
        } else if (error) {
            this.error = 'Could not load questions. Please try again.';
        }
    }

    get currentQuestion() {
        return this.questions[this.currentIndex];
    }

    get questionNumber() {
        return this.currentIndex + 1;
    }

    get totalQuestions() {
        return this.questions.length;
    }

    get progress() {
        if (!this.questions.length) return 0;
        return Math.round((this.questionNumber / this.totalQuestions) * 100);
    }

    get isFirst() {
        return this.currentIndex === 0;
    }

    get isLast() {
        return this.currentIndex === this.questions.length - 1;
    }

    get options() {
        if (!this.currentQuestion) return [];
        const selected = this.selectedAnswers[this.currentQuestion.id];
        return this.currentQuestion.options.map((text) => ({
            text,
            checked: text === selected
        }));
    }

    get score() {
        return this.questions.filter(
            (q) => this.selectedAnswers[q.id] === q.correctAnswer
        ).length;
    }

    handleSelect(event) {
        this.selectedAnswers = {
            ...this.selectedAnswers,
            [this.currentQuestion.id]: event.target.value
        };
    }

    handleNext() {
        if (!this.isLast) this.currentIndex++;
    }

    handlePrevious() {
        if (!this.isFirst) this.currentIndex--;
    }

    handleSubmit() {
        this.showResult = true;
    }

    handleRestart() {
        this.currentIndex = 0;
        this.selectedAnswers = {};
        this.showResult = false;
    }
}
