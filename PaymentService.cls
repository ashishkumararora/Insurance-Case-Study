/**
 * @description Payment Service - Handles all payment operations
 * Part of our Service layer transformation
 */
public with sharing class PaymentService {
    
    /**
     * @description Process payment for a claim
     * @param claim The claim to process payment for
     */
    public static void processPayment(Claim__c claim) {
        try {
            System.debug('Processing payment for claim: ' + claim.Name + ', Amount: $' + claim.Claim_Amount__c);
            
            // Mock payment processing - in real system this would call external payment gateway
            // Simulate payment processing
            Boolean paymentSuccess = simulatePaymentProcessing(claim);
            
            if (paymentSuccess) {
                claim.Payment_Status__c = 'Paid';
                claim.Payment_Date__c = System.now();
                claim.Payment_Reference__c = 'PAY-' + System.currentTimeMillis();
                claim.Status__c = 'Paid';
            } else {
                claim.Payment_Status__c = 'Failed';
                claim.Payment_Error__c = 'Payment processing failed';
                throw new PaymentException('Payment processing failed for claim: ' + claim.Name);
            }
            
        } catch (Exception e) {
            System.debug('Error processing payment for claim ' + claim.Id + ': ' + e.getMessage());
            claim.Payment_Status__c = 'Failed';
            claim.Payment_Error__c = e.getMessage();
            throw e;
        }
    }
    
    /**
     * @description Process payments for multiple claims
     * @param claims List of claims to process payments for
     */
    public static void processPayments(List<Claim__c> claims) {
        for (Claim__c claim : claims) {
            try {
                processPayment(claim);
            } catch (Exception e) {
                System.debug('Error processing payment for claim ' + claim.Id + ': ' + e.getMessage());
                // Continue with next claim
            }
        }
    }
    
    /**
     * @description Simulate payment processing
     * @param claim The claim to process
     * @return True if payment successful, false otherwise
     */
    private static Boolean simulatePaymentProcessing(Claim__c claim) {
        // Simulate 95% success rate
        return Math.random() > 0.05;
    }
    
    /**
     * @description Custom exception for payment processing errors
     */
    public class PaymentException extends Exception {}
}

