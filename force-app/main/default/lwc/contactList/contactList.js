import { LightningElement, api, track } from 'lwc';
import deleteContact from '@salesforce/apex/AccountController.deleteContact';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactList extends LightningElement {
    @api contacts = []; // default to empty array to avoid undefined.length errors
    @track error;
    @track modalVisible = false;
    @track modalTitle;
    @track modalObject;
    @track modalRecordId;
    @track modalFields = [];
    @track accountId;
    @api accountName;

   
    handleEdit(event) {
        const contactId = event.currentTarget.dataset.id;
        
        this.dispatchEvent(new CustomEvent('editcontact', { detail: contactId }));
    }
 // EDIT CONTACT
    handleEditContact(event) {
        alert('editContact');
        const contactId = event.currentTarget.dataset.id;
        this.modalTitle = 'Edit Contact';
        this.modalObject = 'Contact';
        this.modalRecordId = contactId;
        this.modalFields = ['FirstName', 'LastName', 'Email', 'Phone'];
        this.modalVisible = true;
    }
    handleDelete(event) {
        const contactId = event.currentTarget.dataset.id;
        deleteContact({ contactId })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Contact deleted successfully',
                        variant: 'success'
                    })
                );
                this.contacts = this.contacts.filter(c => c.Id !== contactId);
            })
            .catch(error => {
                this.error = error;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error deleting contact',
                        message: error.body?.message || error.message,
                        variant: 'error'
                    })
                );
            });
    }
     handleModalClose() {
    // alert('Contact edit model close');
        this.modalVisible = false;
    }

}