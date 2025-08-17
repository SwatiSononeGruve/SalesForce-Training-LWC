import { LightningElement, track } from 'lwc';
import getForecastForQuarter from '@salesforce/apex/ForecastTrackerController.getForecastForQuarter';

export default class ForecastTracker extends LightningElement {
    @track selectedQuarter = 1;
    @track selectedYear = new Date().getFullYear();
    @track useFiscal = false;
    @track forecastData;
    @track error;

    quarterOptions = [
        { label: 'Q1', value: 1 },
        { label: 'Q2', value: 2 },
        { label: 'Q3', value: 3 },
        { label: 'Q4', value: 4 }
    ];

    columns = [
        { label: 'Bucket', fieldName: 'bucketName', type: 'text' },
        { label: 'Opportunity Count', fieldName: 'oppCount', type: 'number' },
        { label: 'Expected Revenue', fieldName: 'expectedRevenue', type: 'currency' },
        { label: 'Actual Revenue', fieldName: 'actualRevenue', type: 'currency' },
        { label: 'Accuracy %', fieldName: 'accuracyPercent', type: 'percent' }
    ];

    connectedCallback() {
        this.loadForecast();
    }

    handleQuarterChange(event) {
        this.selectedQuarter = event.detail.value;
    }
    handleYearChange(event) {
        this.selectedYear = event.detail.value;
    }
    handleFiscalChange(event) {
        this.useFiscal = event.target.checked;
    }

    loadForecast() {
        getForecastForQuarter({
            quarter: parseInt(this.selectedQuarter, 10),
            year: parseInt(this.selectedYear, 10),
            useFiscal: this.useFiscal,
            ownerId: null
        })
        .then(result => {
            this.forecastData = result;
            this.error = undefined;
        })
        .catch(error => {
            this.error = error.body ? error.body.message : error;
            this.forecastData = undefined;
        });
    }
}