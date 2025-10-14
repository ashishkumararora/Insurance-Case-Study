/**
 * @description THE GOD CLASS - Everything in one massive class
 * This class demonstrates all the anti-patterns we want to avoid:
 * - Violation of Single Responsibility Principle
 * - SOQL in loops
 * - Mixed concerns (data access, business logic, external integrations)
 * - No separation of concerns
 * - Impossible to test effectively
 * - Performance issues
 * 
 * This is what we're transforming step by step!
 */
public with sharing class ClaimProcessor {
    
    // Static variables for everything - no proper configuration management
    private static final Decimal HIGH_VALUE_THRESHOLD = 10000;
    private static final Decimal AUTO_CLAIM_THRESHOLD = 5000;
    private static final Integer BATCH_SIZE = 200;
    
    /**
     * @description The main processing method - does EVERYTHING
     * This is the heart of our God Class nightmare
     */
    public static void processClaims(List<Claim__c> claims) {
        System.debug('Processing ' + claims.size() + ' claims');
        
        // 1. Validate claims (mixed with data access)
        List<Claim__c> validClaims = new List<Claim__c>();
        for (Claim__c claim : claims) {
            if (validateClaim(claim)) {
                validClaims.add(claim);
            }
        }
        
        // 2. Process each claim individually (SOQL in loop!)
        List<Claim__c> processedClaims = new List<Claim__c>();
        for (Claim__c claim : validClaims) {
            try {
                processIndividualClaim(claim);
                processedClaims.add(claim);
            } catch (Exception e) {
                System.debug('Error processing claim ' + claim.Id + ': ' + e.getMessage());
                // Send error email (mixed concerns!)
                sendErrorEmail(claim, e.getMessage());
            }
        }
        
        // 3. Update claims (no bulkification)
        if (!processedClaims.isEmpty()) {
            update processedClaims;
        }
        
        // 4. Send notifications (mixed concerns)
        sendNotificationEmails(processedClaims);
        
        // 5. Log audit trail (mixed concerns)
        logAuditTrail(processedClaims);
    }
    
    /**
     * @description Validates a single claim - does everything validation-related
     */
    private static Boolean validateClaim(Claim__c claim) {
        // SOQL query for every claim validation!
        Policy__c policy = [
            SELECT Id, Status__c, Coverage_Type__c, Policy_Holder__c, 
                   Premium_Amount__c, Effective_Date__c, Expiration_Date__c
            FROM Policy__c 
            WHERE Id = :claim.Policy__c 
            LIMIT 1
        ];
        
        // Basic validation
        if (policy.Status__c != 'Active') {
            claim.Status__c = 'Rejected';
            claim.Rejection_Reason__c = 'Policy is not active';
            return false;
        }
        
        if (claim.Claim_Amount__c == null || claim.Claim_Amount__c <= 0) {
            claim.Status__c = 'Rejected';
            claim.Rejection_Reason__c = 'Invalid claim amount';
            return false;
        }
        
        // Coverage validation
        if (!isCoverageValid(claim, policy)) {
            claim.Status__c = 'Rejected';
            claim.Rejection_Reason__c = 'Claim not covered by policy';
            return false;
        }
        
        // Claim type specific validation
        if (claim.Claim_Type__c == 'Auto' && claim.Claim_Amount__c > AUTO_CLAIM_THRESHOLD) {
            // Another SOQL query for every auto claim!
            List<Document__c> policeReports = [
                SELECT Id FROM Document__c 
                WHERE Claim__c = :claim.Id 
                AND Document_Type__c = 'Police Report'
                LIMIT 1
            ];
            
            if (policeReports.isEmpty()) {
                claim.Status__c = 'Rejected';
                claim.Rejection_Reason__c = 'Police report required for auto claims over $' + AUTO_CLAIM_THRESHOLD;
                return false;
            }
        }
        
        // Health claim validation
        if (claim.Claim_Type__c == 'Health') {
            // Another SOQL query!
            List<Document__c> medicalRecords = [
                SELECT Id FROM Document__c 
                WHERE Claim__c = :claim.Id 
                AND Document_Type__c = 'Medical Record'
                LIMIT 1
            ];
            
            if (medicalRecords.isEmpty()) {
                claim.Status__c = 'Rejected';
                claim.Rejection_Reason__c = 'Medical records required for health claims';
                return false;
            }
        }
        
        // Home claim validation
        if (claim.Claim_Type__c == 'Home') {
            // Another SOQL query!
            List<Document__c> inspectionReports = [
                SELECT Id FROM Document__c 
                WHERE Claim__c = :claim.Id 
                AND Document_Type__c = 'Inspection Report'
                LIMIT 1
            ];
            
            if (inspectionReports.isEmpty()) {
                claim.Status__c = 'Rejected';
                claim.Rejection_Reason__c = 'Inspection report required for home claims';
                return false;
            }
        }
        
        return true;
    }
    
    /**
     * @description Checks if claim is covered by policy
     */
    private static Boolean isCoverageValid(Claim__c claim, Policy__c policy) {
        // More business logic mixed with data access
        if (claim.Claim_Type__c == 'Auto' && policy.Coverage_Type__c != 'Auto') {
            return false;
        }
        if (claim.Claim_Type__c == 'Health' && policy.Coverage_Type__c != 'Health') {
            return false;
        }
        if (claim.Claim_Type__c == 'Home' && policy.Coverage_Type__c != 'Home') {
            return false;
        }
        return true;
    }
    
    /**
     * @description Processes individual claim - does everything
     */
    private static void processIndividualClaim(Claim__c claim) {
        // Set initial status
        claim.Status__c = 'Under Review';
        claim.Processed_Date__c = System.now();
        claim.Processed_By__c = UserInfo.getUserId();
        
        // Calculate processing fee (business logic)
        claim.Processing_Fee__c = calculateProcessingFee(claim);
        
        // Check if manager approval needed
        if (claim.Claim_Amount__c > HIGH_VALUE_THRESHOLD) {
            claim.Manager_Approval_Required__c = true;
            claim.Status__c = 'Pending Manager Approval';
            
            // Send approval request email (mixed concerns!)
            sendManagerApprovalEmail(claim);
        } else {
            // Auto-approve small claims
            claim.Status__c = 'Approved';
            claim.Approved_Date__c = System.now();
            claim.Approved_By__c = UserInfo.getUserId();
            
            // Process payment (mixed concerns!)
            processPayment(claim);
        }
        
        // Update claim
        update claim;
    }
    
    /**
     * @description Calculates processing fee - business logic mixed everywhere
     */
    private static Decimal calculateProcessingFee(Claim__c claim) {
        Decimal baseFee = 50;
        Decimal percentageFee = claim.Claim_Amount__c * 0.02; // 2% of claim amount
        
        if (claim.Claim_Type__c == 'Auto') {
            baseFee = 75; // Higher fee for auto claims
        } else if (claim.Claim_Type__c == 'Health') {
            baseFee = 100; // Highest fee for health claims
        }
        
        return baseFee + percentageFee;
    }
    
    /**
     * @description Processes payment - external integration mixed with business logic
     */
    private static void processPayment(Claim__c claim) {
        try {
            // Mock payment processing - in real system this would call external API
            System.debug('Processing payment for claim ' + claim.Id + ' amount: ' + claim.Claim_Amount__c);
            
            // Update claim with payment info
            claim.Payment_Status__c = 'Paid';
            claim.Payment_Date__c = System.now();
            claim.Payment_Reference__c = 'PAY-' + System.currentTimeMillis();
            
        } catch (Exception e) {
            System.debug('Payment processing failed for claim ' + claim.Id + ': ' + e.getMessage());
            claim.Payment_Status__c = 'Failed';
            claim.Payment_Error__c = e.getMessage();
        }
    }
    
    /**
     * @description Sends error email - notification logic mixed with processing
     */
    private static void sendErrorEmail(Claim__c claim, String errorMessage) {
        // Mock email sending - in real system this would use Email API
        System.debug('Sending error email for claim ' + claim.Id + ': ' + errorMessage);
    }
    
    /**
     * @description Sends notification emails - notification logic mixed with processing
     */
    private static void sendNotificationEmails(List<Claim__c> claims) {
        for (Claim__c claim : claims) {
            // Mock email sending
            System.debug('Sending notification email for claim ' + claim.Id);
        }
    }
    
    /**
     * @description Sends manager approval email - notification logic mixed with processing
     */
    private static void sendManagerApprovalEmail(Claim__c claim) {
        // Mock email sending
        System.debug('Sending manager approval email for claim ' + claim.Id);
    }
    
    /**
     * @description Logs audit trail - logging mixed with processing
     */
    private static void logAuditTrail(List<Claim__c> claims) {
        List<Audit_Log__c> auditLogs = new List<Audit_Log__c>();
        
        for (Claim__c claim : claims) {
            Audit_Log__c log = new Audit_Log__c();
            log.Claim__c = claim.Id;
            log.Action__c = 'Processed';
            log.User__c = UserInfo.getUserId();
            log.Timestamp__c = System.now();
            log.Details__c = 'Claim processed with status: ' + claim.Status__c;
            auditLogs.add(log);
        }
        
        if (!auditLogs.isEmpty()) {
            insert auditLogs;
        }
    }
    
    /**
     * @description Bulk processing method - also violates best practices
     */
    public static void processBulkClaims(List<Claim__c> claims) {
        // Process in chunks but still has all the same problems
        for (Integer i = 0; i < claims.size(); i += BATCH_SIZE) {
            Integer endIndex = Math.min(i + BATCH_SIZE, claims.size());
            List<Claim__c> batch = new List<Claim__c>();
            for (Integer j = i; j < endIndex; j++) {
                batch.add(claims[j]);
            }
            
            try {
                processClaims(batch);
            } catch (Exception e) {
                System.debug('Error processing batch: ' + e.getMessage());
                // Continue with next batch - no rollback mechanism
            }
        }
    }
    
    /**
     * @description Get claims by status - data access mixed with business logic
     */
    public static List<Claim__c> getClaimsByStatus(String status) {
        // SOQL query in service class - should be in selector
        return [
            SELECT Id, Name, Claim_Amount__c, Status__c, Claim_Type__c, 
                   Policy__c, Created_Date__c, Processed_Date__c
            FROM Claim__c 
            WHERE Status__c = :status 
            ORDER BY Created_Date__c DESC
            LIMIT 1000
        ];
    }
    
    /**
     * @description Get claims by policy - data access mixed with business logic
     */
    public static List<Claim__c> getClaimsByPolicy(Id policyId) {
        // Another SOQL query in service class
        return [
            SELECT Id, Name, Claim_Amount__c, Status__c, Claim_Type__c,
                   Policy__c, Created_Date__c, Processed_Date__c
            FROM Claim__c 
            WHERE Policy__c = :policyId 
            ORDER BY Created_Date__c DESC
        ];
    }
    
    /**
     * @description Update claim status - data access mixed with business logic
     */
    public static void updateClaimStatus(Id claimId, String newStatus) {
        Claim__c claim = [
            SELECT Id, Status__c, Claim_Amount__c, Manager_Approval_Required__c
            FROM Claim__c 
            WHERE Id = :claimId 
            LIMIT 1
        ];
        
        claim.Status__c = newStatus;
        
        if (newStatus == 'Approved' && claim.Manager_Approval_Required__c) {
            claim.Approved_Date__c = System.now();
            claim.Approved_By__c = UserInfo.getUserId();
            processPayment(claim);
        }
        
        update claim;
        
        // Log audit trail
        Audit_Log__c log = new Audit_Log__c();
        log.Claim__c = claimId;
        log.Action__c = 'Status Updated';
        log.User__c = UserInfo.getUserId();
        log.Timestamp__c = System.now();
        log.Details__c = 'Status changed to: ' + newStatus;
        insert log;
    }
}

/**
 * PROBLEMS WITH THIS GOD CLASS:
 * 
 * 1. VIOLATION OF SINGLE RESPONSIBILITY PRINCIPLE
 *    - Data access (SOQL queries)
 *    - Business logic (validation, calculations)
 *    - External integrations (payment processing, email)
 *    - Audit logging
 *    - Notification sending
 * 
 * 2. PERFORMANCE ISSUES
 *    - SOQL queries inside loops
 *    - No bulkification
 *    - Individual DML operations
 * 
 * 3. TESTABILITY PROBLEMS
 *    - Cannot test individual components
 *    - External dependencies hard to mock
 *    - Mixed concerns make unit testing difficult
 * 
 * 4. MAINTAINABILITY NIGHTMARE
 *    - 500+ lines of mixed concerns
 *    - Hard to understand what the class does
 *    - Changes in one area affect others
 * 
 * 5. SECURITY CONCERNS
 *    - No proper data access controls
 *    - Business logic exposed in service layer
 * 
 * 6. SCALABILITY ISSUES
 *    - Cannot handle large volumes efficiently
 *    - No proper error handling
 *    - No rollback mechanisms
 * 
 * THIS IS WHAT WE'RE GOING TO TRANSFORM!
 */
