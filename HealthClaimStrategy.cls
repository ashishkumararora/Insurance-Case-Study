/**
 * @description Health Claim Processing Strategy
 * Handles all health claim specific processing logic
 */
public with sharing class HealthClaimStrategy implements IClaimProcessingStrategy {
    
    private ClaimConfiguration config;
    
    public HealthClaimStrategy() {
        this.config = ClaimConfiguration.getInstance();
    }
    
    /**
     * @description Process a health claim
     * @param claim The health claim to process
     * @return Processing result
     */
    public ClaimProcessingResult processClaim(Claim__c claim) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // Health-specific processing logic
            System.debug('Processing health claim: ' + claim.Name);
            
            // Check for required medical records
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Medical Record')) {
                result.addError('Medical records required for health claims');
                return result;
            }
            
            // Check for medical codes validation
            if (requiresMedicalCodeValidation(claim)) {
                if (!validateMedicalCodes(claim)) {
                    result.addError('Invalid or missing medical codes');
                    return result;
                }
            }
            
            // Set health-specific processing fee
            claim.Processing_Fee__c = calculateProcessingFee(claim);
            
            // Set initial status
            claim.Status__c = 'Under Review';
            claim.Processed_Date__c = System.now();
            claim.Processed_By__c = UserInfo.getUserId();
            
            // Health claims typically require manager approval for higher amounts
            if (claim.Claim_Amount__c > config.getHighValueThreshold()) {
                claim.Manager_Approval_Required__c = true;
                claim.Status__c = 'Pending Manager Approval';
            } else {
                // Auto-approve small health claims
                claim.Status__c = 'Approved';
                claim.Approved_Date__c = System.now();
                claim.Approved_By__c = UserInfo.getUserId();
            }
            
            result.setSuccess(true);
            
        } catch (Exception e) {
            result.addError('Error processing health claim: ' + e.getMessage());
            result.setSuccess(false);
        }
        
        return result;
    }
    
    /**
     * @description Validate a health claim
     * @param claim The health claim to validate
     * @return Validation result
     */
    public ClaimValidationResult validateClaim(Claim__c claim) {
        ClaimValidationResult result = new ClaimValidationResult(claim);
        
        // Basic validation
        if (!isValidClaimAmount(claim)) {
            result.addError('Invalid claim amount');
        }
        
        if (!isValidPolicy(claim)) {
            result.addError('Invalid or inactive policy');
        }
        
        if (!isValidCoverage(claim)) {
            result.addError('Claim not covered by health policy');
        }
        
        // Health-specific validation
        if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Medical Record')) {
            result.addError('Medical records required for health claims');
        }
        
        // Check for medical codes validation
        if (requiresMedicalCodeValidation(claim)) {
            if (!validateMedicalCodes(claim)) {
                result.addError('Invalid or missing medical codes');
            }
        }
        
        return result;
    }
    
    /**
     * @description Get the claim type this strategy handles
     * @return 'Health'
     */
    public String getClaimType() {
        return 'Health';
    }
    
    /**
     * @description Calculate processing fee for health claims
     * @param claim The claim to calculate fee for
     * @return The processing fee amount
     */
    public Decimal calculateProcessingFee(Claim__c claim) {
        Decimal baseFee = config.getHealthProcessingFee();
        Decimal percentageFee = claim.Claim_Amount__c * config.getProcessingFeePercentage();
        
        // Additional fee for high-value health claims
        if (claim.Claim_Amount__c > config.getHighValueThreshold()) {
            baseFee += 50; // Additional $50 for high-value health claims
        }
        
        return baseFee + percentageFee;
    }
    
    /**
     * @description Get required documents for health claims
     * @return List of required document types
     */
    public List<String> getRequiredDocuments() {
        return new List<String>{
            'Medical Record',
            'Receipt'
        };
    }
    
    /**
     * @description Check if claim requires special handling
     * @param claim The claim to check
     * @return True if special handling is required
     */
    public Boolean requiresSpecialHandling(Claim__c claim) {
        // Health claims over $50,000 require special handling
        return claim.Claim_Amount__c > 50000;
    }
    
    /**
     * @description Check if claim amount is valid
     * @param claim The claim to check
     * @return True if valid, false otherwise
     */
    private Boolean isValidClaimAmount(Claim__c claim) {
        return claim.Claim_Amount__c != null && claim.Claim_Amount__c > 0;
    }
    
    /**
     * @description Check if policy is valid
     * @param claim The claim to check
     * @return True if valid, false otherwise
     */
    private Boolean isValidPolicy(Claim__c claim) {
        return claim.Policy__c != null && 
               claim.Policy__r != null && 
               claim.Policy__r.Status__c == 'Active';
    }
    
    /**
     * @description Check if claim is covered by policy
     * @param claim The claim to check
     * @return True if covered, false otherwise
     */
    private Boolean isValidCoverage(Claim__c claim) {
        if (claim.Policy__r == null) {
            return false;
        }
        
        return claim.Policy__r.Coverage_Type__c == 'Health';
    }
    
    /**
     * @description Check if medical code validation is required
     * @param claim The claim to check
     * @return True if medical code validation is required
     */
    private Boolean requiresMedicalCodeValidation(Claim__c claim) {
        // Medical code validation required for claims over $5,000
        return claim.Claim_Amount__c > 5000;
    }
    
    /**
     * @description Validate medical codes
     * @param claim The claim to validate
     * @return True if medical codes are valid
     */
    private Boolean validateMedicalCodes(Claim__c claim) {
        // In a real implementation, this would validate against medical code databases
        // For now, we'll assume all medical codes are valid
        return true;
    }
}

