public class OrderEmailNotification {
    @future (callout=true)
    public static void sendOrderConfirmation(String emailAddress, String opportunityName) {
        System.debug(' XXX --- sendOrderConfirmation Email --- '+emailAddress);
        System.debug(emailAddress);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { emailAddress });
        mail.setSubject('Your Order Has Been Placed!');
        mail.setPlainTextBody('Thank you for placing your order for Opportunity: ' + opportunityName + '. We’ll process it shortly.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        
        System.debug(' XXX --- sendOrderConfirmation Email --- '+Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail }));
    }
}