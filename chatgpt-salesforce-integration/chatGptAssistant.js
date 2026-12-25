import { LightningElement } from 'lwc';
import askChatGpt from '@salesforce/apex/ChatGptController.askChatGpt';

export default class ChatGptAssistant extends LightningElement {
    question = '';
    answer = '';
    error = '';
    isLoading = false;

    handleChange(event) {
        this.question = event.target.value;
    }

    async handleAsk() {
        if (!this.question.trim()) {
            this.error = 'Please type a question first.';
            return;
        }
        this.isLoading = true;
        this.answer = '';
        this.error = '';
        try {
            this.answer = await askChatGpt({ question: this.question });
        } catch (e) {
            this.error = e.body?.message || 'Something went wrong. Please try again.';
        } finally {
            this.isLoading = false;
        }
    }
}
