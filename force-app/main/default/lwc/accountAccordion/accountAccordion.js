import { LightningElement, wire, track } from 'lwc';
import { getListUi } from 'lightning/uiListApi';
import { deleteRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
import Title from '@salesforce/schema/Contact.Title';
import CONTACT_OBJECT from '@salesforce/schema/Contact';

export default class AccountAccordion extends LightningElement {
    @track accounts = [];
    @track showNewAccountForm = false;
    @track showEditAccountForm = false;
    @track showNewContactForm = false;
    @track editingId = null;
    @track selectedAccountId;
    @track error;
    @track selectedAccountName;
    @track contactDefaultValues;

    accountFields = [];
    contactFields = [];

    // Fetch Accounts
    wiredListViewResult;
    // Step 1: Get all Account field API names dynamically
    @wire(getObjectInfo, { objectApiName: ACCOUNT_OBJECT })
    objectInfoHandler({ data, error }) {
        if (data) {

            //this.accountFields = Object.keys(data.fields);
            //console.log('All Account Fields:', this.accountFields);
            const excludedFields = ['CreatedById', 'LastModifiedById','CreatedDate', 'LastModifiedDate', 'SystemModstamp', 'LastActivityDate', 'LastViewedDate', 'LastReferencedDate','RecordTypeId','ShippingAddress','BillingAddress'];
            this.accountFields = Object.keys(data.fields).filter(fieldName => !excludedFields.includes(fieldName));

        } else if (error) {
            console.error('Error fetching object info', error);
        }
    }

    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    objectInfoHandler1({ data, error }) {
        if (data) {
           // this.contactFields = Object.keys(data.fields); 
           // console.log('All Account Fields:', this.contactFields);
           const excludedFields = ['CreatedById', 'LastModifiedById','CreatedDate', 'LastModifiedDate', 'SystemModstamp', 'LastActivityDate', 'LastViewedDate', 'LastReferencedDate','MailingAddress'];
           this.contactFields = Object.keys(data.fields).filter(fieldName => !excludedFields.includes(fieldName));

        } else if (error) {
            console.error('Error fetching object info', error);
        }
    }
    // Step 2: Get Accounts using List View
    @wire(getListUi, {
        objectApiName: ACCOUNT_OBJECT,
        listViewApiName: 'AllAccounts'
    })
    listViewHandler(result) {
        this.wiredListViewResult = result;
        const { data, error } = result;

        if (data) {
            this.accounts = data.records.records.map(row => {
                let acc = { Id: row.fields.Id.value };
                this.accountFields.forEach(field => {
                    acc[field] = row.fields[field]?.value ?? 'N/A';
                });
                return acc;
            });
            console.log('Accounts:', this.accounts);
        } else if (error) {
            console.error('Error fetching accounts', error);
        }
    }

    // New Account
    openNewAccountForm() {
        this.showNewAccountForm = true;
    }

    handleCreateSuccess() {
        this.showNewAccountForm = false;
        refreshApex(this.wiredListViewResult);
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'New Account created successfully!',
                variant: 'success'
            })
        );
    }

    handleCreateCancel() {
        this.showNewAccountForm = false;
    }

    // Edit Account
    handleEdit(event) {
        this.editingId = event.target.dataset.id;
        this.showEditAccountForm = true;
    }

    handleEditCancel() {
        this.editingId = null;
        this.showEditAccountForm = false;
    }

    handleEditSuccess() {
        this.editingId = null;
        this.showEditAccountForm = false;
        refreshApex(this.wiredListViewResult);
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'New Account edited successfully!',
                variant: 'success'
            })
        );
    }

    // Delete Account
    async handleDelete(event) {
        const recordId = event.target.dataset.id;
        try {
            await deleteRecord(recordId);
            this.accounts = this.accounts.filter(acc => acc.Id !== recordId);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'New Account deleted successfully!',
                    variant: 'success'
                })
            );
        } catch (error) {
            console.error('Delete error:', error);
            this.error = 'Failed to delete account';
        }
    }

    handleNewContact(event) {
        this.selectedAccountId = event.target.dataset.id;
        const account = this.accounts.find(acc => acc.Id === this.selectedAccountId);
        this.selectedAccountName = account?.Name || 'Selected Account';
        this.showNewContactForm = true;
    }


    handleNewContactSuccess(_event) {
        // Close modal
        this.showNewContactForm = false;
        refreshApex(this.wiredListViewResult);

        // Optional: show toast
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'New Contact created successfully!',
                variant: 'success'
            })
        );

    }


    handleNewContactCancel() {
        this.showNewContactForm = false;
        this.contactDefaultValues = {};
    }
}