import { LightningElement, api, track } from 'lwc';

export default class ContactListTable extends LightningElement {
    @track contacts = [];
    @track selectedRows = [];

    columns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Email', fieldName: 'Email' }
    ];

    // Private variable for Flow input
    _contactJson = '[]';

    @api
    get contactJson() {
        return this._contactJson;
    }
    set contactJson(value) {
        this._contactJson = value || '[]';
        try {
            this.contacts = JSON.parse(this._contactJson);
        } catch (error) {
            console.error('Error parsing contact JSON: ', error);
            this.contacts = [];
        }
    }

    // Flow output property
    @api
    get updatedJson() {
        return JSON.stringify(this.contacts);
    }
    set updatedJson(value) {
        try {
            this.contacts = JSON.parse(value || '[]');
        } catch (error) {
            this.contacts = [];
        }
    }

    handleDelete(event) {
        const contactId = event.target.dataset.id;
        this.contacts = this.contacts.filter(c => c.Id !== contactId);
        this.dispatchEvent(new CustomEvent('valuechange', { detail: this.updatedJson }));
    }

    handleRowSelection(event) {
        this.selectedRows = event.detail.selectedRows;
        console.log('Selected Rows:', this.selectedRows);
    }

    handleDeleteSelected() {
        const selectedIds = new Set(this.selectedRows.map(row => row.Id));
        this.contacts = this.contacts.filter(c => !selectedIds.has(c.Id));
        this.dispatchEvent(new CustomEvent('valuechange', { detail: this.updatedJson }));
    }
}
