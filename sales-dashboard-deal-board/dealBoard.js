import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getDashboardData from '@salesforce/apex/SalesDashboardController.getDashboardData';

export default class DealBoard extends NavigationMixin(LightningElement) {
    dashboard;
    error;

    @wire(getDashboardData)
    wiredDashboard({ data, error }) {
        if (data) {
            this.dashboard = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.dashboard = undefined;
        }
    }

    get hasData() {
        return !!this.dashboard;
    }

    // Child-to-parent: dealStageColumn fires "dealclick" with the record Id.
    handleDealClick(event) {
        const recordId = event.detail.recordId;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Opportunity',
                actionName: 'view'
            }
        });
    }
}
