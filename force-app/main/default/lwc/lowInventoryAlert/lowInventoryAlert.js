import { LightningElement, track, wire } from 'lwc';
import getLowStockProducts from '@salesforce/apex/ProductController.getLowStockProducts';

export default class LowInventoryAlert extends LightningElement {
    @track lowStockProducts = [];

    @wire(getLowStockProducts)
    wiredProducts({ error, data }) {
        if (data) {
            this.lowStockProducts = data;
        } else if (error) {
            console.error(error);
        }
    }

    get isEmpty() {
        return this.lowStockProducts.length === 0;
    }
}