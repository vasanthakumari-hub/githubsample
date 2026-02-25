javascript
// opportunityList.js
import { LightningElement, wire } from 'lwc';
import getLatestOpportunities from '@salesforce/apex/LatestOpportunitiesService.getLatestOpportunities';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

const COLUMNS = [
    { label: 'Name', fieldName: 'name', type: 'text', sortable: false },
    { label: 'Close Date', fieldName: 'closeDate', type: 'date', sortable: false },
    { label: 'Stage', fieldName: 'stageName', type: 'text', sortable: false },
    {
        label: 'Actions',
        type: 'button',
        typeAttributes: {
            label: 'Edit',
            title: 'Edit Opportunity',
            name: 'edit',
            variant: 'brand',
            disabled: { fieldName: 'editButtonDisabled' }
        },
        cellAttributes: { alignment: 'center' }
    }
];

export default class OpportunityList extends NavigationMixin(LightningElement) {
    opportunities;
    errorMessage = '';
    isLoading = true;
    hasError = false;
    columns = COLUMNS;

    @wire(getLatestOpportunities)
    wiredOpportunities({ error, data }) {
        this.isLoading = false;
        this.hasError = false;
        if (data) {
            this.opportunities = data.map(opp => ({
                ...opp,
                editButtonDisabled: !opp.isEditable
            }));
            this.errorMessage = '';
        } else if (error) {
            this.opportunities = undefined;
            this.errorMessage = this.reduceError(error);
            this.hasError = true;
        }
    }

    handleRowAction(event) {
        const { action, row } = event.detail;
        if (action.name === 'edit' && row.isEditable) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: row.opportunityId,
                    objectApiName: 'Opportunity',
                    actionName: 'edit'
                }
            });
        } else if (action.name === 'edit') {
            this.showToast('Permission', 'You do not have permission to edit this record.', 'warning');
        }
    }

    handleDatatableAction = (event) => {
        this.handleRowAction(event);
    }

    renderedCallback() {
        if (!this._hasRegisteredHandler && this.template.querySelector('lightning-datatable')) {
            this.template.querySelector('lightning-datatable').addEventListener('rowaction', this.handleDatatableAction);
            this._hasRegisteredHandler = true;
        }
    }

    reduceError(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map(e => e.message).join(', ');
        } else if (typeof error?.body?.message === 'string') {
            return error.body.message;
        }
        return 'Unknown error';
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}
