import { LightningElement, track, wire } from 'lwc';
import getAccountsWithContacts from '@salesforce/apex/AccountController.getAccountsWithContacts';
import deleteAccount from '@salesforce/apex/AccountController.deleteAccount';

export default class ParentComponent extends LightningElement {
    @track accounts = [];
    activeAccountId;

    @wire(getAccountsWithContacts)
    wiredAccounts({ data, error }) {
        if (data) {
            this.accounts = data.map(acc => ({
            Id: acc.Id,
            Name: acc.Name||'',
            Phone: acc.Phone || '',
            Industry: acc.Industry || '',
            BillingCity: acc.BillingCity || '',
            Contacts: acc.Contacts || []
        }));
        } else if (error) {
            console.error(error);
        }
    }

    handleNewAccount() {
        console.log('Open New Account Modal');
    }

    handleAccountToggle(event) {
        this.activeAccountId = event.detail.openSections[0];
    }

    editAccount(event) {
        console.log('Edit Account Id:', event.target.dataset.id);
    }

    deleteAccount(event) {
        const accountId = event.target.dataset.id;
        deleteAccount({ accountId })
            .then(() => {
                this.accounts = this.accounts.filter(acc => acc.Id !== accountId);
            })
            .catch(error => {
                console.error(error);
            });
    }
}