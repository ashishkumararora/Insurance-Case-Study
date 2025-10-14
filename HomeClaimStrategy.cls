/**
 * @description Home Claim Processing Strategy
 * Handles all home claim specific processing logic
 */
public with sharing class HomeClaimStrategy implements IClaimProcessingStrategy {
    
    private ClaimConfiguration config;
    
    public HomeClaimStrategy() {
        this.config = ClaimConfiguration.getInstance();
    }
    
    /**
     * @description Process a home claim
     * @param claim The home claim to process
     * @return Processing result
     */
    public ClaimProcessingResult processClaim(Claim__c claim) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // Home-specific processing logic
            System.debug('Processing home claim: ' + claim.Name);
            
            // Check for required inspection report
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Inspection Report')) {
                result.addError('Inspection report required for home claims');
                return result;
            }
            
            // Check for damage assessment
            if (requiresDamageAssessment(claim)) {
                if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Estimate')) {
                    result.addError('Damage estimate required for home claims');
                    return result;
                }
            }
            
            // Set home-specific processing fee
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
                // Auto-approve small home claims
                claim.Status__c = 'Approved';
                claim.Approved_Date__c = System.now();
                claim.Approved_By__c = UserInfo.getUserId();
            }
            
            result.setSuccess(true);
            
        } catch (Exception e) {
            result.addError('Error processing home claim: ' + e.getMessage());
            result.setSuccess(false);
        }
        
        return result;
    }
    
    /**
     * @description Validate a home claim
     * @param claim The home claim to validate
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
            result.addError('Claim not covered by home policy');
        }
        
        // Home-specific validation
        if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Inspection Report')) {
            result.addError('Inspection report required for home claims');
        }
        
        // Check for damage assessment
        if (requiresDamageAssessment(claim)) {
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Estimate')) {
                result.addError('Damage estimate required for home claims');
            }
        }
        
        return result;
    }
    
    /**
     * @description Get the claim type this strategy handles
     * @return 'Home'
     */
    public String getClaimType() {
        return 'Home';
    }
    
    /**
     * @description Calculate processing fee for home claims
     * @param claim The claim to calculate fee for
     * @return The processing fee amount
     */
    public Decimal calculateProcessingFee(Claim__c claim) {
        Decimal baseFee = config.getHomeProcessingFee();
        Decimal percentageFee = claim.Claim_Amount__c * config.getProcessingFeePercentage();
        
        // Additional fee for high-value home claims
        if (claim.Claim_Amount__c > config.getHighValueThreshold()) {
            baseFee += 35; // Additional $35 for high-value home claims
        }
        
        return baseFee + percentageFee;
    }
    
    /**
     * @description Get required documents for home claims
     * @return List of required document types
     */
    public List<String> getRequiredDocuments() {
        return new List<String>{
            'Inspection Report',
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
        // Home claims over $100,000 require special handling
        return claim.Claim_Amount__c > 100000;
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
        
        return claim.Policy__r.Coverage_Type__c == 'Home';
    }
    
    /**
     * @description Check if damage assessment is required
     * @param claim The claim to check
     * @return True if damage assessment is required
     */
    private Boolean requiresDamageAssessment(Claim__c claim) {
        // Damage assessment required for claims over $2,000
        return claim.Claim_Amount__c > 2000;
    }
}

