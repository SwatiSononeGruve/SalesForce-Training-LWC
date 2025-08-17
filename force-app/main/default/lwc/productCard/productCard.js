import { LightningElement, wire, api } from 'lwc';
import getProducts from '@salesforce/apex/ProductController.getProducts';
import addProductToOpportunity from '@salesforce/apex/ProductController.addProductToOpportunity';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ProductCards extends LightningElement {
    @api recordId; // Opportunity ID
    products;
    error;

    @wire(getProducts)
    wiredProducts({ data, error }) {
        if (data) {
            this.products = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.products = undefined;
        }
    }

    handleAddToOpportunity(event) {
        const productId = event.target.dataset.id;
        addProductToOpportunity({ opportunityId: this.recordId, productId })
            // .then(() => {
            //     return refreshApex(this.wiredLineItemsResult);
            // })
            .then(() => {
                this.showToast('Success', 'Product added to opportunity', 'success');
            })
            .catch(error => {
                this.showToast('Error', error.body?.message || error.message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}