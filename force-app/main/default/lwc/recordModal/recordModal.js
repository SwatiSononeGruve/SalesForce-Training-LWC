import { LightningElement, api, track } from 'lwc';
import upsertRecord from '@salesforce/apex/AccountController.upsertRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class RecordModal extends LightningElement {
  @api visible = false;
  @api title = '';
  @api objectApiName = '';
  @api recordId = null; // if null => new record mode
  @api fields = [];      // array of API field names for new record inputs
  @api prefillAccountId=null;
  @track fieldData = [];

  get isEdit() {
    return this.recordId !== null && this.recordId !== undefined && this.recordId !== '';
  }

  connectedCallback() {
    console.log('Modal loaded with objectApiName:', this.objectApiName);
    if (!this.isEdit) {
      // Initialize empty inputs for new record
      this.fieldData = this.fields.map(f => ({ name: f, value: '' }));
      let accountIdValue = '';

        if (Array.isArray(this.prefillAccountId) && this.prefillAccountId.length > 0) {
            accountIdValue = this.prefillAccountId[0]?.Id || ''; 
        } else if (typeof this.prefillAccountId === 'object' && this.prefillAccountId?.value) {
            accountIdValue = this.prefillAccountId.value;
        } else if (typeof this.prefillAccountId === 'string') {
            accountIdValue = this.prefillAccountId;
        }

        console.log('---------------AccountId-------------:', accountIdValue);

        // Find AccountId entry in fieldData
        let accountField = this.fieldData.find(f => f.name === 'AccountId');

        if (accountField && !accountField.value) {
            accountField.value = accountIdValue;
            console.log('---------------Assigned AccountId-------------:', accountField.value);
        }
    }
    
  }
renderedCallback() {
  console.log('Modal rendered');
  console.log('objectApiName:', this.objectApiName);
}

  handleInputChange(event) {
    const name = event.target.dataset.field;
    const value = event.target.value;
    this.fieldData = this.fieldData.map(field =>
      field.name === name ? { ...field, value } : field
    );
  }

  handleCancel() {
    this.dispatchEvent(new CustomEvent('close'));
     alert('rrrrrrrrrrrrrrrrrrrrrrrrr');
  }

handleSave() {
   //alert('rrrrrrrrrrrrrrrrrrrrrrrrr');
  const fieldValues = this.fieldData.reduce((acc, field) => {
    acc[field.name] = field.value;
    return acc;
  }, {});

  if (this.recordId) {
    fieldValues.Id = this.recordId;
  }
console.log('Saving record: objectApiName=', this.objectApiName);
console.log('Fields to save:', JSON.stringify(fieldValues));

  upsertRecord({
    objectApiName: this.objectApiName,
    fieldValues: fieldValues
  })
  //  alert('rrrrrrrrrrrrrrrrrrrrrrrrr');
  // this.dispatchEvent(new CustomEvent('refresh'));
  // this.dispatchEvent(new CustomEvent('close'));
    .then(() => {
    this.dispatchEvent(new ShowToastEvent({
      title: 'Success',
      message: `${this.objectApiName} saved successfully`,
      variant: 'success'
    }));
    this.dispatchEvent(new CustomEvent('refresh'));
    this.dispatchEvent(new CustomEvent('close'));
  })
  .catch(error => {
    this.dispatchEvent(new ShowToastEvent({
      title: 'Error saving record',
      message: error.body ? error.body.message : error.message,
      variant: 'error'
    }));
  });
}

  handleSuccess() {
    this.dispatchEvent(
      new ShowToastEvent({
        title: 'Success',
        message: `${this.objectApiName} updated successfully`,
        variant: 'success'
      })
    );
    this.dispatchEvent(new CustomEvent('refresh'));
    this.dispatchEvent(new CustomEvent('close'));
  }

  handleError(event) {
    this.dispatchEvent(
      new ShowToastEvent({
        title: 'Error',
        message: event.detail.message,
        variant: 'error'
      })
    );
  }
  handleRecordFormSuccess(event) {
    alert(1);
  // event.detail.id is the Id of saved record
  this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Record saved', variant: 'success' }));
  //this.dispatchEvent(new CustomEvent('refresh'));
  this.dispatchEvent(new CustomEvent('close'));
}

handleRecordFormError(event) {
  this.dispatchEvent(new ShowToastEvent({ title: 'Error', message: event.detail.message, variant: 'error' }));
}

}