/**
 * @description Auto Claim Processing Strategy
 * Handles all auto claim specific processing logic
 */
public with sharing class AutoClaimStrategy implements IClaimProcessingStrategy {
    
    private ClaimConfiguration config;
    
    public AutoClaimStrategy() {
        this.config = ClaimConfiguration.getInstance();
    }
    
    /**
     * @description Process an auto claim
     * @param claim The auto claim to process
     * @return Processing result
     */
    public ClaimProcessingResult processClaim(Claim__c claim) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // Auto-specific processing logic
            System.debug('Processing auto claim: ' + claim.Name);
            
            // Check for police report requirement
            if (claim.Claim_Amount__c > config.getAutoClaimThreshold()) {
                if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Police Report')) {
                    result.addError('Police report required for auto claims over $' + config.getAutoClaimThreshold());
                    return result;
                }
            }
            
            // Check for damage assessment
            if (requiresDamageAssessment(claim)) {
                if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Estimate')) {
                    result.addError('Damage estimate required for auto claims');
                    return result;
                }
            }
            
            // Set auto-specific processing fee
            claim.Processing_Fee__c = calculateProcessingFee(claim);
            
            // Set initial status
            claim.Status__c = 'Under Review';
            claim.Processed_Date__c = System.now();
            claim.Processed_By__c = UserInfo.getUserId();
            
            // Check if manager approval required
            if (claim.Claim_Amount__c > config.getHighValueThreshold()) {
                claim.Manager_Approval_Required__c = true;
                claim.Status__c = 'Pending Manager Approval';
            } else {
                // Auto-approve small auto claims
                claim.Status__c = 'Approved';
                claim.Approved_Date__c = System.now();
                claim.Approved_By__c = UserInfo.getUserId();
            }
            
            result.setSuccess(true);
            
        } catch (Exception e) {
            result.addError('Error processing auto claim: ' + e.getMessage());
            result.setSuccess(false);
        }
        
        return result;
    }
    
    /**
     * @description Validate an auto claim
     * @param claim The auto claim to validate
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
            result.addError('Claim not covered by auto policy');
        }
        
        // Auto-specific validation
        if (claim.Claim_Amount__c > config.getAutoClaimThreshold()) {
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Police Report')) {
                result.addError('Police report required for auto claims over $' + config.getAutoClaimThreshold());
            }
        }
        
        // Check for required estimate
        if (requiresDamageAssessment(claim)) {
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Estimate')) {
                result.addError('Damage estimate required for auto claims');
            }
        }
        
        return result;
    }
    
    /**
     * @description Get the claim type this strategy handles
     * @return 'Auto'
     */
    public String getClaimType() {
        return 'Auto';
    }
    
    /**
     * @description Calculate processing fee for auto claims
     * @param claim The claim to calculate fee for
     * @return The processing fee amount
     */
    public Decimal calculateProcessingFee(Claim__c claim) {
        Decimal baseFee = config.getAutoProcessingFee();
        Decimal percentageFee = claim.Claim_Amount__c * config.getProcessingFeePercentage();
        
        // Additional fee for high-value auto claims
        if (claim.Claim_Amount__c > config.getHighValueThreshold()) {
            baseFee += 25; // Additional $25 for high-value auto claims
        }
        
        return baseFee + percentageFee;
    }
    
    /**
     * @description Get required documents for auto claims
     * @return List of required document types
     */
    public List<String> getRequiredDocuments() {
        return new List<String>{
            'Police Report',
            'Estimate',
            'Receipt'
        };
    }
    
    /**
     * @description Check if claim requires special handling
     * @param claim The claim to check
     * @return True if special handling is required
     */
    public Boolean requiresSpecialHandling(Claim__c claim) {
        // Auto claims over $25,000 require special handling
        return claim.Claim_Amount__c > 25000;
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
        
        return claim.Policy__r.Coverage_Type__c == 'Auto';
    }
    
    /**
     * @description Check if damage assessment is required
     * @param claim The claim to check
     * @return True if damage assessment is required
     */
    private Boolean requiresDamageAssessment(Claim__c claim) {
        // Damage assessment required for claims over $1,000
        return claim.Claim_Amount__c > 1000;
    }
}

