/**
 * @description Fraud Detection Decorator - Detects potential fraud
 * This is the "security layer" in our decorating analogy
 */
public with sharing class FraudDetectionDecorator extends ClaimValidationDecorator {
    
    private ClaimConfiguration config;
    
    public FraudDetectionDecorator(IClaimValidator validator) {
        super(validator);
        this.config = ClaimConfiguration.getInstance();
    }
    
    /**
     * @description Perform fraud detection validation
     * @param claim The claim to validate
     * @param result The existing validation result
     * @return Updated validation result
     */
    protected override ClaimValidationResult performValidation(Claim__c claim, ClaimValidationResult result) {
        // Only perform fraud detection if enabled
        if (!config.isFraudDetectionEnabled()) {
            return result;
        }
        
        // Check for suspicious patterns
        if (isSuspiciousClaim(claim)) {
            result.addError('Claim flagged for potential fraud - requires manual review');
        }
        
        // Check for duplicate claims
        if (hasDuplicateClaims(claim)) {
            result.addError('Duplicate claim detected - requires manual review');
        }
        
        // Check for unusual claim amounts
        if (hasUnusualClaimAmount(claim)) {
            result.addError('Unusual claim amount - requires manual review');
        }
        
        return result;
    }
    
    /**
     * @description Check if claim is suspicious
     * @param claim The claim to check
     * @return True if suspicious, false otherwise
     */
    private Boolean isSuspiciousClaim(Claim__c claim) {
        // Check if claim was submitted very quickly after policy creation
        if (claim.Policy__r != null && claim.Policy__r.Effective_Date__c != null) {
            Date claimDate = Date.today();
            Date policyEffectiveDate = claim.Policy__r.Effective_Date__c;
            
            // If claim is submitted within 7 days of policy effective date, it's suspicious
            if (claimDate.daysBetween(policyEffectiveDate) < 7) {
                return true;
            }
        }
        
        return false;
    }
    
    /**
     * @description Check for duplicate claims
     * @param claim The claim to check
     * @return True if duplicates found, false otherwise
     */
    private Boolean hasDuplicateClaims(Claim__c claim) {
        // Check for claims with same amount and policy within 30 days
        Date thirtyDaysAgo = Date.today().addDays(-30);
        
        Integer duplicateCount = [
            SELECT COUNT() 
            FROM Claim__c 
            WHERE Policy__c = :claim.Policy__c 
            AND Claim_Amount__c = :claim.Claim_Amount__c 
            AND Id != :claim.Id
            AND Created_Date__c >= :thirtyDaysAgo
        ];
        
        return duplicateCount > 0;
    }
    
    /**
     * @description Check for unusual claim amounts
     * @param claim The claim to check
     * @return True if unusual, false otherwise
     */
    private Boolean hasUnusualClaimAmount(Claim__c claim) {
        if (claim.Policy__r == null || claim.Policy__r.Premium_Amount__c == null) {
            return false;
        }
        
        // If claim amount is more than 10x the premium amount, it's unusual
        Decimal premiumAmount = claim.Policy__r.Premium_Amount__c;
        Decimal claimAmount = claim.Claim_Amount__c;
        
        return claimAmount > (premiumAmount * 10);
    }
    
    /**
     * @description Get the validator name
     * @return 'Fraud Detection Decorator'
     */
    public override String getValidatorName() {
        return 'Fraud Detection Decorator';
    }
}










