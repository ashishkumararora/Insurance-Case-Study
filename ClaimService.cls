/**
 * @description SERVICE LAYER - Step 4 of our transformation
 * 
 * The Service layer orchestrates business operations and coordinates between layers.
 * Think of it as the "manager" in a restaurant - they coordinate between the waiter, chef, and other staff.
 * 
 * Benefits of Service Layer Pattern:
 * - Orchestrates complex business operations
 * - Coordinates between different layers
 * - Handles transactions and error management
 * - Provides a clean API for external consumers
 * - Manages cross-cutting concerns (logging, security, etc.)
 * 
 * This replaces the orchestration logic from our God Class
 */
public with sharing class ClaimService {
    
    /**
     * @description Process claims - the main orchestration method
     * This replaces the massive processClaims method from the God Class
     * @param claims List of claims to process
     * @return Processing result with success/failure information
     */
    public static ClaimProcessingResult processClaims(List<Claim__c> claims) {
        ClaimProcessingResult result = new ClaimProcessingResult();
        
        try {
            // 1. Load claims with related data using Selector layer
            List<Claim__c> loadedClaims = ClaimSelector.getClaimsByIds(getClaimIds(claims));
            ClaimDomain claimDomain = new ClaimDomain(loadedClaims);
            
            // 2. Validate claims using Domain layer
            List<ClaimValidationResult> validationResults = claimDomain.validateClaims();
            
            // 3. Separate valid and invalid claims
            List<Claim__c> validClaims = new List<Claim__c>();
            List<Claim__c> invalidClaims = new List<Claim__c>();
            
            for (ClaimValidationResult validationResult : validationResults) {
                if (validationResult.isValid) {
                    validClaims.add(validationResult.claim);
                } else {
                    invalidClaims.add(validationResult.claim);
                    result.addError('Claim ' + validationResult.claim.Name + ': ' + validationResult.getErrorSummary());
                }
            }
            
            // 4. Process valid claims
            if (!validClaims.isEmpty()) {
                ClaimDomain validClaimDomain = new ClaimDomain(validClaims);
                processValidClaims(validClaimDomain, result);
            }
            
            // 5. Handle invalid claims
            if (!invalidClaims.isEmpty()) {
                ClaimDomain invalidClaimDomain = new ClaimDomain(invalidClaims);
                handleInvalidClaims(invalidClaimDomain);
            }
            
            result.setSuccess(true);
            result.setProcessedCount(validClaims.size());
            result.setRejectedCount(invalidClaims.size());
            
        } catch (Exception e) {
            result.setSuccess(false);
            result.addError('System error: ' + e.getMessage());
            System.debug('Error in ClaimService.processClaims: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
        
        return result;
    }
    
    /**
     * @description Process valid claims
     * @param claimDomain Domain object containing valid claims
     * @param result Processing result to update
     */
    private static void processValidClaims(ClaimDomain claimDomain, ClaimProcessingResult result) {
        List<Claim__c> claims = claimDomain.getClaims();
        
        // Calculate processing fees
        claimDomain.calculateProcessingFees();
        
        // Check for claims requiring manager approval
        List<Claim__c> approvalClaims = claimDomain.getClaimsRequiringApproval();
        
        for (Claim__c claim : claims) {
            try {
                // Set initial processing status
                claim.Status__c = 'Under Review';
                claim.Processed_Date__c = System.now();
                claim.Processed_By__c = UserInfo.getUserId();
                
                // Check if manager approval is required
                if (claim.Manager_Approval_Required__c) {
                    claim.Status__c = 'Pending Manager Approval';
                    // Send approval notification
                    NotificationService.sendManagerApprovalNotification(claim);
                } else {
                    // Auto-approve small claims
                    claim.Status__c = 'Approved';
                    claim.Approved_Date__c = System.now();
                    claim.Approved_By__c = UserInfo.getUserId();
                    
                    // Process payment
                    PaymentService.processPayment(claim);
                }
                
            } catch (Exception e) {
                result.addError('Error processing claim ' + claim.Name + ': ' + e.getMessage());
                claim.Status__c = 'Error';
                System.debug('Error processing claim ' + claim.Id + ': ' + e.getMessage());
            }
        }
        
        // Update claims in database
        try {
            update claims;
            result.setUpdatedCount(claims.size());
        } catch (Exception e) {
            result.addError('Error updating claims: ' + e.getMessage());
            throw e;
        }
        
        // Log audit trail
        AuditService.logClaimProcessing(claims);
    }
    
    /**
     * @description Handle invalid claims
     * @param claimDomain Domain object containing invalid claims
     */
    private static void handleInvalidClaims(ClaimDomain claimDomain) {
        List<Claim__c> claims = claimDomain.getClaims();
        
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
            ClaimDomain claimDomain = new ClaimDomain(claims);
            
            // Approve claims
            claimDomain.approveClaims(claimIds, UserInfo.getUserId());
            
            // Process payments for approved claims
            List<Claim__c> approvedClaims = claimDomain.getClaimsByStatus('Approved');
            for (Claim__c claim : approvedClaims) {
                PaymentService.processPayment(claim);
            }
            
            // Update claims
            update claims;
            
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
            ClaimDomain claimDomain = new ClaimDomain(claims);
            
            // Reject claims
            claimDomain.rejectClaims(claimIds, reason);
            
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
     * @description Get claim statistics
     * @return Claim statistics
     */
    public static ClaimStatistics getClaimStatistics() {
        ClaimStatistics stats = new ClaimStatistics();
        
        stats.submittedCount = ClaimSelector.getClaimCountByStatus('Submitted');
        stats.underReviewCount = ClaimSelector.getClaimCountByStatus('Under Review');
        stats.pendingApprovalCount = ClaimSelector.getClaimCountByStatus('Pending Manager Approval');
        stats.approvedCount = ClaimSelector.getClaimCountByStatus('Approved');
        stats.rejectedCount = ClaimSelector.getClaimCountByStatus('Rejected');
        stats.paidCount = ClaimSelector.getClaimCountByStatus('Paid');
        
        stats.submittedAmount = ClaimSelector.getTotalClaimAmountByStatus('Submitted');
        stats.approvedAmount = ClaimSelector.getTotalClaimAmountByStatus('Approved');
        stats.paidAmount = ClaimSelector.getTotalClaimAmountByStatus('Paid');
        
        return stats;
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
 * 1. CLEAR ORCHESTRATION
 *    - Coordinates between layers
 *    - Handles complex workflows
 *    - Manages transactions
 * 
 * 2. ERROR HANDLING
 *    - Proper exception handling
 *    - Graceful error recovery
 *    - Detailed error reporting
 * 
 * 3. SEPARATION OF CONCERNS
 *    - No direct data access
 *    - No business logic
 *    - Focuses on orchestration
 * 
 * 4. TESTABILITY
 *    - Easy to test orchestration logic
 *    - Can mock dependencies
 *    - Clear input/output contracts
 * 
 * 5. MAINTAINABILITY
 *    - Clear method responsibilities
 *    - Easy to modify workflows
 *    - Consistent error handling
 * 
 * 6. REUSABILITY
 *    - Can be used by multiple consumers
 *    - Consistent API
 *    - Handles different scenarios
 * 
 * This is step 4 in our transformation!
 */
