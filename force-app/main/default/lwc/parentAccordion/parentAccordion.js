import { LightningElement, track, wire } from 'lwc';
import getAccountsWithContacts from '@salesforce/apex/AccountController.getAccountsWithContacts';
import deleteAccount from '@salesforce/apex/AccountController.deleteAccount';
import { refreshApex } from '@salesforce/apex';
export default class ParentAccordion extends LightningElement {
    @track accounts = [];
    @track expandedAccountId = null;
    @track modalVisible = false;
    @track modalTitle;
    @track modalObject;
    @track modalRecordId;
    @track modalFields = [];
    @track prefillAccountId = null;
    @track isFlowOpen = false;
    @track flowApiName;
    @track flowInputVariables = [];
    // @track AccountName;
    wiredListViewResult;
    @wire(getAccountsWithContacts)
wiredAccounts(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.accounts = data.map(acc => ({
                ...acc,
                Contacts: acc.Contacts || []
            }));
        } else if (error) {
            console.error(error);
        }
    }

    toggleAccount(event) {
    const accountId = event.currentTarget.dataset.id;
    this.accounts = this.accounts.map(acc => ({
        ...acc,
        isExpanded: acc.Id === accountId ? !acc.isExpanded : false
    }));
}


     openNewAccountForm() {

        const accountId = event.target.dataset.id;
    console.log(accountId);
this.flowApiName = 'Update_account_Screen';
this.flowInputVariables = [
    { name: 'recordId', type: 'String', value: ''}
];
this.isFlowOpen = true;
    // this.modalTitle = 'New Account';
    // this.modalObject = 'Account';
    // this.modalRecordId = null;
    // this.modalFields = ['Name', 'Phone', 'Industry', 'Website'];
    // this.prefillAccountId = null;    // ✅ no account prefill for accounts
    // this.modalVisible = true;
}

    // EDIT ACCOUNT
    handleEditAccount(event) {
    const accountId = event.target.dataset.id;
    console.log(accountId);
this.flowApiName = 'Update_account_Screen';
this.flowInputVariables = [
    { name: 'recordId', type: 'String', value: accountId }
];
this.isFlowOpen = true;
        // const id = event.target.dataset.id;
        // this.modalTitle = 'Edit Account';
        // this.modalObject = 'Account';
        // this.modalRecordId = id;
        // this.modalFields = ['Name', 'Phone', 'Industry', 'Website'];
        // this.modalVisible = true;
    }
handleFlowStatusChange(event) {
    //alert("done");
    console.log('Flow status:', event.detail.status);
    if (event.detail.status === 'FINISHED') {
        this.isFlowOpen = false;
        //this.refreshData();
    }
}

     handleDeleteAccount(event) {
         const accountId = event.target.dataset.id;
    console.log(accountId);
this.flowApiName = 'Update_account_Screen';
this.flowInputVariables = [
    { name: 'recordId', type: 'String', value: accountId },
      {
            name: 'isDelete', // must match the Flow variable API name
            type: 'Boolean',
            value: true
        }
];
this.isFlowOpen = true;


            // const accountId = event.target.dataset.id;
            // deleteAccount({ accountId })
            //     .then(() => {
            //         this.dispatchEvent(
            //             new ShowToastEvent({
            //                 title: 'Success',
            //                 message: 'Account deleted successfully',
            //                 variant: 'success'
            //             })
            //         );
            //         this.contacts = this.Account.filter(a => a.Id !== accountId);
            
            //     })
            //     .catch(error => {
            //         this.error = error;
            //         this.dispatchEvent(
            //             new ShowToastEvent({
            //                 title: 'Error deleting contact',
            //                 message: error.body?.message || error.message,
            //                 variant: 'error'
            //             })
            //         );
            //     });
        }
    // NEW CONTACT
    handleNewContact(event) {
    const accId = event.target.dataset.id;
    this.modalTitle = 'New Contact';
    this.modalObject = 'Contact';
    this.modalRecordId = null;
    this.modalFields = ['FirstName', 'LastName', 'Email', 'Phone','AccountId'];
    this.prefillAccountId = accId;   

    this.modalVisible = true;
    
}


   

    handleModalClose() {
        this.modalVisible = false;
    }

    refreshData() {
        refreshApex(this.wiredListViewResult);
    }

}