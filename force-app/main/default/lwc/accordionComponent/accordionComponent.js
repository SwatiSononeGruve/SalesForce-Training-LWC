import { LightningElement, wire } from 'lwc';
import { getListUi } from 'lightning/uiListApi';

export default class AccountAccordion extends LightningElement {
    accounts = [];
    error;

    @wire(getListUi, {
        objectApiName: 'Account',
        listViewApiName: 'AllAccounts'
    })
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data.records.records.map(record => ({
                Id: record.id,
                Name: record.fields.Name.value,
                Industry: record.fields.Industry?.value || 'N/A',
                Phone: record.fields.Phone?.value || 'N/A',
                contacts: null,
                loading: false,
                error: null
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.accounts = [];
        }
    }

    toggleAccordion(event) {
        const button = event.currentTarget;
        const accountId = button.dataset.id;
        const section = button.closest('.slds-accordion__section');
        const content = section.querySelector('.slds-accordion__content');
        const isExpanded = button.getAttribute('aria-expanded') === 'true';

        button.setAttribute('aria-expanded', String(!isExpanded));
        content.hidden = isExpanded;
        section.classList.toggle('slds-is-open', !isExpanded);

        if (!isExpanded) {
            this.loadContacts(accountId);
        }
    }

    loadContacts(accountId) {
    console.log('Fetching contacts for:', accountId); // ADD THIS

    const index = this.accounts.findIndex(acc => acc.Id === accountId);
    if (index === -1 || this.accounts[index].contacts) {
        return;
    }

    this.accounts[index].loading = true;

    getRelatedListRecords({
        parentRecordId: accountId,
        relatedListId: 'Contact', // Make sure "Contacts" is the correct related list name
        //fields: ['Contact.Id', 'Contact.Name', 'Contact.Email', 'Contact.Phone']
        fields: ['003gL000008S7uoQAC', 'swati sonone', 'swati@vit.edu', '9156361709']
    })
    .then(result => {
        console.log('Related contacts result:', result); // ADD THIS

        const contacts = result.records.map(record => ({
            Id: record.id,
            Name: record.fields.Name.value,
            Email: record.fields.Email?.value || '—',
            Phone: record.fields.Phone?.value || '—'
        }));
        this.accounts[index].contacts = contacts;
        this.accounts[index].loading = false;
        this.accounts = [...this.accounts];
    })
    .catch(error => {
        console.error('Contact fetch error:', error); // ADD THIS

        this.accounts[index].error = error.body?.message || error.message;
        this.accounts[index].loading = false;
        this.accounts = [...this.accounts];
    });
}

}