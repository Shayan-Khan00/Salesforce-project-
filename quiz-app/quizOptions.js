import { LightningElement, api } from 'lwc';

/**
 * quizOptions — shows the four answer options for a question and
 * sends the selected answer up to the parent component with an event.
 */
export default class QuizOptions extends LightningElement {
    @api options = [];
    @api selectedAnswer;

    get optionList() {
        return this.options.map((text) => ({
            text,
            checked: text === this.selectedAnswer
        }));
    }

    handleSelect(event) {
        this.dispatchEvent(new CustomEvent('answerselect', {
            detail: event.target.value
        }));
    }
}
