/**
 * @description Base Claim Validator - The foundation of our validation chain
 * This is the "base cake" in our decorating analogy
 */
public with sharing class BaseClaimValidator implements IClaimValidator {
    
    /**
     * @description Validate basic claim requirements
     * @param claim The claim to validate
     * @return Validation result
     */
    public ClaimValidationResult validate(Claim__c claim) {
        ClaimValidationResult result = new ClaimValidationResult(claim);
        
        // Basic validation - the foundation
        if (claim.Claim_Amount__c == null || claim.Claim_Amount__c <= 0) {
            result.addError('Invalid claim amount');
        }
        
        if (String.isBlank(claim.Claim_Type__c)) {
            result.addError('Claim type is required');
        }
        
        if (claim.Policy__c == null) {
            result.addError('Policy is required');
        }
        
        if (claim.Policy__r == null || claim.Policy__r.Status__c != 'Active') {
            result.addError('Policy must be active');
        }
        
        if (claim.Policy__r != null && claim.Claim_Type__c != claim.Policy__r.Coverage_Type__c) {
            result.addError('Claim type must match policy coverage type');
        }
        
        return result;
    }
    
    /**
     * @description Get the validator name
     * @return 'Base Claim Validator'
     */
    public String getValidatorName() {
        return 'Base Claim Validator';
    }
}

