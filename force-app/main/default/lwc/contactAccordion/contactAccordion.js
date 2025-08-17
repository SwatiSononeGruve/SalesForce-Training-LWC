import { LightningElement, api, wire, track } from 'lwc';
import { getRelatedListRecords } from 'lightning/uiRelatedListApi';
import { deleteRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactAccordion extends LightningElement {
    @api accountId;
    @track contacts = [];
    @track showEditModal = false;
    @track editingId = null;
    @api refreshFlag;
    error;
    wiredContactsResult;

    contactFields = [];

    @wire(getRelatedListRecords, {
        parentRecordId: '$accountId',
        relatedListId: 'Contacts',
        fields: ['Contact.Id', 'Contact.Name', 'Contact.Email', 'Contact.Phone']
    })
    wiredContacts(result) {
        this.wiredContactsResult = result;
        const { data, error } = result;

        if (data) {
            this.contacts = data.records.map(row => {
                return {
                    Id: row.fields.Id.value,
                    Name: row.fields.Name.value,
                    Email: row.fields.Email?.value || 'N/A',
                    Phone: row.fields.Phone?.value || 'N/A'
                };
            });
            this.error = undefined;
        } else if (error) {
            this.error = 'Error fetching contacts';
            console.error(error);
        }
    }

    /** Refresh contacts externally (e.g., from parent) */
    @api refreshContacts() {
        return refreshApex(this.wiredContactsResult);
    }


    // === Edit Logic ===
    handleEdit(event) {
        this.editingId = event.target.dataset.id;
        this.showEditModal = true;
    }

    closeEditModal() {
        this.editingId = null;
        this.showEditModal = false;
    }

    handleEditSuccess() {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Contact updated successfully',
            variant: 'success'
        }));

        this.closeEditModal();
        refreshApex(this.wiredContactsResult);
    }

    // === Delete Logic ===
    async handleDelete(event) {
        const recordId = event.target.dataset.id;
        try {
            await deleteRecord(recordId);

            this.dispatchEvent(new ShowToastEvent({
                title: 'Deleted',
                message: 'Contact deleted successfully',
                variant: 'success'
            }));

            refreshApex(this.wiredContactsResult);
        } catch (error) {
            console.error('Delete Error', error);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error deleting contact',
                message: error.body?.message || 'Unknown error',
                variant: 'error'
            }));
        }
    }
}