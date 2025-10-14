/**
 * @description FACADE PATTERN - Step 8 of our transformation
 * 
 * The Facade pattern provides a simplified interface to a complex subsystem.
 * Think of it as the "restaurant host" - customers don't talk to the chef, dishwasher,
 * and cashier separately. They talk to the host, who coordinates everything behind the scenes.
 * 
 * Benefits of Facade Pattern:
 * - Simple, clean API for complex operations
 * - Hides complexity of the underlying system
 * - Provides a single point of entry
 * - Easy to use and understand
 * - Decouples clients from subsystem
 * - Makes the system more maintainable
 * 
 * This replaces the complex, scattered API from our God Class
 */
public with sharing class ClaimFacade {
    
    /**
     * @description Process a single claim - the main entry point
     * @param claim The claim to process
     * @return Processing result
     */
    public static ClaimProcessingResult processClaim(Claim__c claim) {
        return processClaims(new List<Claim__c>{claim});
    }
    
    /**
     * @description Process multiple claims - the main entry point
     * @param claims List of claims to process
     * @return Processing result
     */
    public static ClaimProcessingResult processClaims(List<Claim__c> claims) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // 1. Load claims with related data
            List<Claim__c> loadedClaims = ClaimSelector.getClaimsByIds(getClaimIds(claims));
            
            // 2. Validate claims using decorator pattern
            IClaimValidator validator = ClaimValidatorFactory.getStandardValidator();
            List<Claim__c> validClaims = new List<Claim__c>();
            List<Claim__c> invalidClaims = new List<Claim__c>();
            
            for (Claim__c claim : loadedClaims) {
                ClaimValidationResult validationResult = validator.validate(claim);
                if (validationResult.isValid) {
                    validClaims.add(claim);
                } else {
                    invalidClaims.add(claim);
                    result.addError('Claim ' + claim.Name + ': ' + validationResult.getErrorSummary());
                }
            }
            
            // 3. Process valid claims using strategy pattern
            if (!validClaims.isEmpty()) {
                processValidClaims(validClaims, result);
            }
            
            // 4. Handle invalid claims
            if (!invalidClaims.isEmpty()) {
                handleInvalidClaims(invalidClaims);
            }
            
            result.setSuccess(true);
            result.setProcessedCount(validClaims.size());
            result.setRejectedCount(invalidClaims.size());
            
        } catch (Exception e) {
            result.setSuccess(false);
            result.addError('System error: ' + e.getMessage());
            System.debug('Error in ClaimFacade.processClaims: ' + e.getMessage());
        }
        
        return result;
    }
    
    /**
     * @description Process valid claims using strategy pattern
     * @param claims List of valid claims
     * @param result Processing result to update
     */
    private static void processValidClaims(List<Claim__c> claims, ClaimProcessingResult result) {
        for (Claim__c claim : claims) {
            try {
                // Get appropriate strategy for claim type
                IClaimProcessingStrategy strategy = ClaimProcessingStrategyFactory.getStrategy(claim.Claim_Type__c);
                
                // Process claim using strategy
                ClaimProcessingResult strategyResult = strategy.processClaim(claim);
                
                if (!strategyResult.isSuccess()) {
                    result.addError('Claim ' + claim.Name + ': ' + strategyResult.getErrorSummary());
                }
                
            } catch (Exception e) {
                result.addError('Error processing claim ' + claim.Name + ': ' + e.getMessage());
                claim.Status__c = 'Error';
            }
        }
        
        // Update claims in database
        try {
            update claims;
            result.setUpdatedCount(claims.size());
        } catch (Exception e) {
            result.addError('Error updating claims: ' + e.getMessage());
        }
        
        // Log audit trail
        AuditService.logClaimProcessing(claims);
    }
    
    /**
     * @description Handle invalid claims
     * @param claims List of invalid claims
     */
    private static void handleInvalidClaims(List<Claim__c> claims) {
        for (Claim__c claim : claims) {
            claim.Status__c = 'Rejected';
            claim.Processed_Date__c = System.now();
            claim.Processed_By__c = UserInfo.getUserId();
        }
        
        try {
            update claims;
        } catch (Exception e) {
            System.debug('Error updating invalid claims: ' + e.getMessage());
        }
        
        // Log audit trail
        AuditService.logClaimRejection(claims);
    }
    
    /**
     * @description Process bulk claims efficiently
     * @param claims List of claims to process
     * @return Processing result
     */
    public static ClaimProcessingResult processBulkClaims(List<Claim__c> claims) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        ClaimConfiguration config = ClaimConfiguration.getInstance();
        Integer batchSize = config.getBatchSize();
        
        try {
            // Process claims in batches
            for (Integer i = 0; i < claims.size(); i += batchSize) {
                Integer endIndex = Math.min(i + batchSize, claims.size());
                List<Claim__c> batch = new List<Claim__c>();
                for (Integer j = i; j < endIndex; j++) {
                    batch.add(claims[j]);
                }
                
                ClaimProcessingResult batchResult = processClaims(batch);
                
                // Aggregate results
                result.mergeResults(batchResult);
                
                // If batch failed, log error but continue with next batch
                if (!batchResult.isSuccess()) {
                    result.addError('Batch ' + (i / batchSize + 1) + ' failed: ' + batchResult.getErrorSummary());
                }
            }
            
            result.setSuccess(true);
            
        } catch (Exception e) {
            result.setSuccess(false);
            result.addError('Bulk processing error: ' + e.getMessage());
        }
        
        return result;
    }
    
    /**
     * @description Approve claims (typically called by managers)
     * @param claimIds List of claim IDs to approve
     * @return Processing result
     */
    public static ClaimProcessingResult approveClaims(List<Id> claimIds) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // Load claims
            List<Claim__c> claims = ClaimSelector.getClaimsByIds(claimIds);
            
            // Approve claims
            for (Claim__c claim : claims) {
                claim.Status__c = 'Approved';
                claim.Approved_Date__c = System.now();
                claim.Approved_By__c = UserInfo.getUserId();
            }
            
            // Update claims
            update claims;
            
            // Process payments for approved claims
            PaymentService.processPayments(claims);
            
            // Log audit trail
            AuditService.logClaimApproval(claims);
            
            result.setSuccess(true);
            result.setProcessedCount(claims.size());
            
        } catch (Exception e) {
            result.setSuccess(false);
            result.addError('Error approving claims: ' + e.getMessage());
        }
        
        return result;
    }
    
    /**
     * @description Reject claims
     * @param claimIds List of claim IDs to reject
     * @param reason Rejection reason
     * @return Processing result
     */
    public static ClaimProcessingResult rejectClaims(List<Id> claimIds, String reason) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // Load claims
            List<Claim__c> claims = ClaimSelector.getClaimsByIds(claimIds);
            
            // Reject claims
            for (Claim__c claim : claims) {
                claim.Status__c = 'Rejected';
                claim.Rejection_Reason__c = reason;
                claim.Processed_Date__c = System.now();
                claim.Processed_By__c = UserInfo.getUserId();
            }
            
            // Update claims
            update claims;
            
            // Log audit trail
            AuditService.logClaimRejection(claims);
            
            result.setSuccess(true);
            result.setProcessedCount(claims.size());
            
        } catch (Exception e) {
            result.setSuccess(false);
            result.addError('Error rejecting claims: ' + e.getMessage());
        }
        
        return result;
    }
    
    /**
     * @description Transition claims to a new status in bulk
     * @param claimIds List of claim IDs to transition
     * @param newStatus The target status
     * @param reason Optional reason for the transition
     * @return Transition result
     */
    public static BulkTransitionResult transitionClaims(List<Id> claimIds, String newStatus, String reason) {
        try {
            // Load claims
            List<Claim__c> claims = ClaimSelector.getClaimsByIds(claimIds);
            
            // Create bulk transition object
            BulkClaimStateTransition bulkTransition = new BulkClaimStateTransition(claims);
            
            // Perform bulk transition
            return bulkTransition.transitionToStatus(newStatus, reason);
            
        } catch (Exception e) {
            BulkTransitionResult result = new BulkTransitionResult();
            result.setSuccess(false);
            result.addError('Error transitioning claims: ' + e.getMessage());
            return result;
        }
    }
    
    /**
     * @description Get claim statistics
     * @return Claim statistics
     */
    public static ClaimStatistics getClaimStatistics() {
        return ClaimService.getClaimStatistics();
    }
    
    /**
     * @description Get claims by status
     * @param status The status to filter by
     * @return List of claims with the specified status
     */
    public static List<Claim__c> getClaimsByStatus(String status) {
        return ClaimSelector.getClaimsByStatus(status);
    }
    
    /**
     * @description Get claims by policy
     * @param policyId The policy ID
     * @return List of claims for the policy
     */
    public static List<Claim__c> getClaimsByPolicy(Id policyId) {
        return ClaimSelector.getClaimsByPolicy(policyId);
    }
    
    /**
     * @description Get claims requiring manager approval
     * @return List of claims pending manager approval
     */
    public static List<Claim__c> getClaimsRequiringApproval() {
        return ClaimSelector.getClaimsRequiringManagerApproval();
    }
    
    /**
     * @description Get high-value claims
     * @param threshold The amount threshold
     * @return List of high-value claims
     */
    public static List<Claim__c> getHighValueClaims(Decimal threshold) {
        return ClaimSelector.getHighValueClaims(threshold);
    }
    
    /**
     * @description Get claims by date range
     * @param startDate Start date for the range
     * @param endDate End date for the range
     * @return List of claims created within the date range
     */
    public static List<Claim__c> getClaimsByDateRange(Date startDate, Date endDate) {
        return ClaimSelector.getClaimsByDateRange(startDate, endDate);
    }
    
    /**
     * @description Get claims by type
     * @param claimType The type of claim
     * @return List of claims of the specified type
     */
    public static List<Claim__c> getClaimsByType(String claimType) {
        return ClaimSelector.getClaimsByType(claimType);
    }
    
    /**
     * @description Get claims with pending payments
     * @return List of approved claims with pending payments
     */
    public static List<Claim__c> getClaimsWithPendingPayments() {
        return ClaimSelector.getClaimsWithPendingPayments();
    }
    
    /**
     * @description Get claims for bulk processing
     * @param batchSize Maximum number of claims to return
     * @return List of claims ready for processing
     */
    public static List<Claim__c> getClaimsForBulkProcessing(Integer batchSize) {
        return ClaimSelector.getClaimsForBulkProcessing(batchSize);
    }
    
    /**
     * @description Get single claim by ID
     * @param claimId The claim ID
     * @return Single claim record or null if not found
     */
    public static Claim__c getClaimById(Id claimId) {
        return ClaimSelector.getClaimById(claimId);
    }
    
    /**
     * @description Check if claim exists
     * @param claimId The claim ID to check
     * @return True if claim exists, false otherwise
     */
    public static Boolean claimExists(Id claimId) {
        return ClaimSelector.claimExists(claimId);
    }
    
    /**
     * @description Get claim count by status
     * @param status The status to count
     * @return Number of claims with the specified status
     */
    public static Integer getClaimCountByStatus(String status) {
        return ClaimSelector.getClaimCountByStatus(status);
    }
    
    /**
     * @description Get total claim amount by status
     * @param status The status to sum
     * @return Total amount of claims with the specified status
     */
    public static Decimal getTotalClaimAmountByStatus(String status) {
        return ClaimSelector.getTotalClaimAmountByStatus(status);
    }
    
    /**
     * @description Get configuration summary
     * @return String summary of configuration
     */
    public static String getConfigurationSummary() {
        return ClaimConfiguration.getInstance().getConfigurationSummary();
    }
    
    /**
     * @description Get supported claim types
     * @return List of supported claim types
     */
    public static List<String> getSupportedClaimTypes() {
        return ClaimProcessingStrategyFactory.getSupportedClaimTypes();
    }
    
    /**
     * @description Check if claim type is supported
     * @param claimType The claim type to check
     * @return True if supported, false otherwise
     */
    public static Boolean isClaimTypeSupported(String claimType) {
        return ClaimProcessingStrategyFactory.isClaimTypeSupported(claimType);
    }
    
    /**
     * @description Helper method to extract claim IDs
     * @param claims List of claims
     * @return List of claim IDs
     */
    private static List<Id> getClaimIds(List<Claim__c> claims) {
        List<Id> claimIds = new List<Id>();
        for (Claim__c claim : claims) {
            claimIds.add(claim.Id);
        }
        return claimIds;
    }
}

/**
 * KEY IMPROVEMENTS OVER GOD CLASS:
 * 
 * 1. SIMPLE, CLEAN API
 *    - Easy to understand and use
 *    - Consistent method signatures
 *    - Clear documentation
 * 
 * 2. HIDDEN COMPLEXITY
 *    - Complex operations hidden behind simple methods
 *    - No need to understand internal architecture
 *    - Focus on business operations
 * 
 * 3. SINGLE POINT OF ENTRY
 *    - All claim operations through one class
 *    - Consistent behavior across the system
 *    - Easy to maintain and modify
 * 
 * 4. DECOUPLED CLIENTS
 *    - Clients don't depend on internal implementation
 *    - Easy to change internal structure
 *    - Better testability
 * 
 * 5. MAINTAINABLE CODE
 *    - Changes to internal structure don't affect clients
 *    - Easy to add new features
 *    - Clear separation of concerns
 * 
 * 6. PERFORMANCE OPTIMIZED
 *    - Efficient bulk operations
 *    - Proper error handling
 *    - Optimized database access
 * 
 * This completes our transformation from God Class to Enterprise Architecture!
 */
