/**
 * @description DOMAIN LAYER - Step 2 of our transformation
 * 
 * The Domain layer encapsulates business logic and rules.
 * Think of it as the "chef" in a restaurant - it knows how to work with the ingredients.
 * 
 * Benefits of Domain Pattern:
 * - Encapsulates business logic
 * - Enforces business rules
 * - Provides rich domain objects
 * - Easy to test business logic
 * - Consistent behavior across the application
 * 
 * This replaces the scattered business logic from our God Class
 */
public with sharing class ClaimDomain {
    
    private List<Claim__c> claims;
    private Map<Id, Claim__c> claimMap;
    
    /**
     * @description Constructor for domain object
     * @param claims List of claim records
     */
    public ClaimDomain(List<Claim__c> claims) {
        this.claims = claims;
        this.claimMap = new Map<Id, Claim__c>(claims);
    }
    
    /**
     * @description Get all claims in this domain
     * @return List of claims
     */
    public List<Claim__c> getClaims() {
        return this.claims;
    }
    
    /**
     * @description Get claim by ID
     * @param claimId The claim ID
     * @return Claim record or null if not found
     */
    public Claim__c getClaimById(Id claimId) {
        return this.claimMap.get(claimId);
    }
    
    /**
     * @description Validate all claims in the domain
     * This encapsulates all the validation logic from the God Class
     * @return List of validation results
     */
    public List<ClaimValidationResult> validateClaims() {
        List<ClaimValidationResult> results = new List<ClaimValidationResult>();
        
        for (Claim__c claim : claims) {
            ClaimValidationResult result = validateClaim(claim);
            results.add(result);
        }
        
        return results;
    }
    
    /**
     * @description Validate a single claim
     * @param claim The claim to validate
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
            result.addError('Claim not covered by policy');
        }
        
        // Claim type specific validation
        if (claim.Claim_Type__c == 'Auto') {
            validateAutoClaim(claim, result);
        } else if (claim.Claim_Type__c == 'Health') {
            validateHealthClaim(claim, result);
        } else if (claim.Claim_Type__c == 'Home') {
            validateHomeClaim(claim, result);
        }
        
        return result;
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
        
        return claim.Claim_Type__c == claim.Policy__r.Coverage_Type__c;
    }
    
    /**
     * @description Validate auto claim specific requirements
     * @param claim The claim to validate
     * @param result The validation result to update
     */
    private void validateAutoClaim(Claim__c claim, ClaimValidationResult result) {
        Decimal autoThreshold = ClaimConfiguration.getInstance().getAutoClaimThreshold();
        
        if (claim.Claim_Amount__c > autoThreshold) {
            // Check for required police report
            if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Police Report')) {
                result.addError('Police report required for auto claims over $' + autoThreshold);
            }
        }
    }
    
    /**
     * @description Validate health claim specific requirements
     * @param claim The claim to validate
     * @param result The validation result to update
     */
    private void validateHealthClaim(Claim__c claim, ClaimValidationResult result) {
        if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Medical Record')) {
            result.addError('Medical records required for health claims');
        }
    }
    
    /**
     * @description Validate home claim specific requirements
     * @param claim The claim to validate
     * @param result The validation result to update
     */
    private void validateHomeClaim(Claim__c claim, ClaimValidationResult result) {
        if (!DocumentSelector.hasRequiredDocument(claim.Id, 'Inspection Report')) {
            result.addError('Inspection report required for home claims');
        }
    }
    
    /**
     * @description Calculate processing fees for all claims
     * This encapsulates the fee calculation logic from the God Class
     */
    public void calculateProcessingFees() {
        for (Claim__c claim : claims) {
            claim.Processing_Fee__c = calculateProcessingFee(claim);
        }
    }
    
    /**
     * @description Calculate processing fee for a single claim
     * @param claim The claim to calculate fee for
     * @return The processing fee amount
     */
    public Decimal calculateProcessingFee(Claim__c claim) {
        ClaimConfiguration config = ClaimConfiguration.getInstance();
        
        Decimal baseFee = config.getBaseProcessingFee();
        Decimal percentageFee = claim.Claim_Amount__c * config.getProcessingFeePercentage();
        
        // Type-specific fees
        if (claim.Claim_Type__c == 'Auto') {
            baseFee = config.getAutoProcessingFee();
        } else if (claim.Claim_Type__c == 'Health') {
            baseFee = config.getHealthProcessingFee();
        } else if (claim.Claim_Type__c == 'Home') {
            baseFee = config.getHomeProcessingFee();
        }
        
        return baseFee + percentageFee;
    }
    
    /**
     * @description Check if claims require manager approval
     * @return List of claims requiring approval
     */
    public List<Claim__c> getClaimsRequiringApproval() {
        List<Claim__c> approvalClaims = new List<Claim__c>();
        Decimal highValueThreshold = ClaimConfiguration.getInstance().getHighValueThreshold();
        
        for (Claim__c claim : claims) {
            if (claim.Claim_Amount__c > highValueThreshold) {
                claim.Manager_Approval_Required__c = true;
                approvalClaims.add(claim);
            }
        }
        
        return approvalClaims;
    }
    
    /**
     * @description Set claim status
     * @param claimId The claim ID
     * @param newStatus The new status
     * @param reason Optional reason for status change
     */
    public void setClaimStatus(Id claimId, String newStatus, String reason) {
        Claim__c claim = getClaimById(claimId);
        if (claim != null) {
            claim.Status__c = newStatus;
            if (reason != null) {
                claim.Rejection_Reason__c = reason;
            }
        }
    }
    
    /**
     * @description Approve claims
     * @param claimIds List of claim IDs to approve
     * @param approverId The user ID of the approver
     */
    public void approveClaims(List<Id> claimIds, Id approverId) {
        for (Id claimId : claimIds) {
            Claim__c claim = getClaimById(claimId);
            if (claim != null) {
                claim.Status__c = 'Approved';
                claim.Approved_Date__c = System.now();
                claim.Approved_By__c = approverId;
            }
        }
    }
    
    /**
     * @description Reject claims
     * @param claimIds List of claim IDs to reject
     * @param reason The rejection reason
     */
    public void rejectClaims(List<Id> claimIds, String reason) {
        for (Id claimId : claimIds) {
            Claim__c claim = getClaimById(claimId);
            if (claim != null) {
                claim.Status__c = 'Rejected';
                claim.Rejection_Reason__c = reason;
            }
        }
    }
    
    /**
     * @description Get claims by status
     * @param status The status to filter by
     * @return List of claims with the specified status
     */
    public List<Claim__c> getClaimsByStatus(String status) {
        List<Claim__c> filteredClaims = new List<Claim__c>();
        
        for (Claim__c claim : claims) {
            if (claim.Status__c == status) {
                filteredClaims.add(claim);
            }
        }
        
        return filteredClaims;
    }
    
    /**
     * @description Get claims by type
     * @param claimType The type to filter by
     * @return List of claims of the specified type
     */
    public List<Claim__c> getClaimsByType(String claimType) {
        List<Claim__c> filteredClaims = new List<Claim__c>();
        
        for (Claim__c claim : claims) {
            if (claim.Claim_Type__c == claimType) {
                filteredClaims.add(claim);
            }
        }
        
        return filteredClaims;
    }
    
    /**
     * @description Get total claim amount
     * @return Total amount of all claims
     */
    public Decimal getTotalClaimAmount() {
        Decimal total = 0;
        for (Claim__c claim : claims) {
            if (claim.Claim_Amount__c != null) {
                total += claim.Claim_Amount__c;
            }
        }
        return total;
    }
    
    /**
     * @description Get total processing fees
     * @return Total processing fees for all claims
     */
    public Decimal getTotalProcessingFees() {
        Decimal total = 0;
        for (Claim__c claim : claims) {
            if (claim.Processing_Fee__c != null) {
                total += claim.Processing_Fee__c;
            }
        }
        return total;
    }
}


/**
 * KEY IMPROVEMENTS OVER GOD CLASS:
 * 
 * 1. ENCAPSULATED BUSINESS LOGIC
 *    - All validation rules in one place
 *    - Consistent business behavior
 *    - Easy to modify business rules
 * 
 * 2. RICH DOMAIN OBJECTS
 *    - Methods that make sense for the domain
 *    - Clear, descriptive method names
 *    - Domain-specific operations
 * 
 * 3. SEPARATION OF CONCERNS
 *    - Business logic separated from data access
 *    - No SOQL queries in domain layer
 *    - Focused on business rules
 * 
 * 4. TESTABILITY
 *    - Easy to test business logic in isolation
 *    - No external dependencies
 *    - Clear input/output contracts
 * 
 * 5. REUSABILITY
 *    - Can be used by multiple service layers
 *    - Consistent behavior across the application
 *    - Easy to extend with new business rules
 * 
 * 6. MAINTAINABILITY
 *    - Business rules in one place
 *    - Easy to understand and modify
 *    - Clear separation from technical concerns
 * 
 * This is step 2 in our transformation!
 */
