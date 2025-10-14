/**
 * @description SELECTOR LAYER - Step 1 of our transformation
 * 
 * The Selector layer is responsible for ALL data access operations.
 * Think of it as the "waiter" in a restaurant - it knows how to get what you need.
 * 
 * Benefits of Selector Pattern:
 * - Centralized data access logic
 * - Easy to mock for testing
 * - Consistent query patterns
 * - Security enforcement in one place
 * - Performance optimization through caching
 * 
 * This replaces all the scattered SOQL queries from our God Class
 */
public with sharing class ClaimSelector {
    
    /**
     * @description Base query for claims with all related data
     * This single query replaces multiple scattered queries in the God Class
     */
    private static String getClaimQuery() {
        return 'SELECT Id, Name, Claim_Amount__c, Claim_Type__c, Status__c, ' +
               'Policy__c, Policy__r.Name, Policy__r.Status__c, Policy__r.Coverage_Type__c, ' +
               'Policy__r.Policy_Holder__c, Policy__r.Premium_Amount__c, ' +
               'Policy__r.Effective_Date__c, Policy__r.Expiration_Date__c, ' +
               'Processing_Fee__c, Manager_Approval_Required__c, Rejection_Reason__c, ' +
               'Processed_Date__c, Processed_By__c, Processed_By__r.Name, ' +
               'Approved_Date__c, Approved_By__c, Approved_By__r.Name, ' +
               'Payment_Status__c, Payment_Date__c, Payment_Reference__c, Payment_Error__c, ' +
               'Created_Date__c, CreatedById, CreatedBy.Name ' +
               'FROM Claim__c ';
    }
    
    /**
     * @description Get claims by status - replaces scattered queries in God Class
     * @param status The claim status to filter by
     * @return List of claims with the specified status
     */
    public static List<Claim__c> getClaimsByStatus(String status) {
        String query = getClaimQuery() + 
                      'WHERE Status__c = :status ' +
                      'ORDER BY Created_Date__c DESC ' +
                      'LIMIT 1000';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims by policy - replaces scattered queries in God Class
     * @param policyId The policy ID to filter by
     * @return List of claims for the specified policy
     */
    public static List<Claim__c> getClaimsByPolicy(Id policyId) {
        String query = getClaimQuery() + 
                      'WHERE Policy__c = :policyId ' +
                      'ORDER BY Created_Date__c DESC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims by IDs - efficient bulk query
     * @param claimIds List of claim IDs
     * @return List of claims with the specified IDs
     */
    public static List<Claim__c> getClaimsByIds(List<Id> claimIds) {
        if (claimIds.isEmpty()) {
            return new List<Claim__c>();
        }
        
        String query = getClaimQuery() + 
                      'WHERE Id IN :claimIds';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims requiring manager approval
     * @return List of claims pending manager approval
     */
    public static List<Claim__c> getClaimsRequiringManagerApproval() {
        String query = getClaimQuery() + 
                      'WHERE Manager_Approval_Required__c = true ' +
                      'AND Status__c = \'Pending Manager Approval\' ' +
                      'ORDER BY Created_Date__c ASC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get high-value claims (over threshold)
     * @param threshold The amount threshold
     * @return List of high-value claims
     */
    public static List<Claim__c> getHighValueClaims(Decimal threshold) {
        String query = getClaimQuery() + 
                      'WHERE Claim_Amount__c > :threshold ' +
                      'ORDER BY Claim_Amount__c DESC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims by date range
     * @param startDate Start date for the range
     * @param endDate End date for the range
     * @return List of claims created within the date range
     */
    public static List<Claim__c> getClaimsByDateRange(Date startDate, Date endDate) {
        String query = getClaimQuery() + 
                      'WHERE DAY_ONLY(Created_Date__c) >= :startDate ' +
                      'AND DAY_ONLY(Created_Date__c) <= :endDate ' +
                      'ORDER BY Created_Date__c DESC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims by type
     * @param claimType The type of claim (Auto, Health, Home)
     * @return List of claims of the specified type
     */
    public static List<Claim__c> getClaimsByType(String claimType) {
        String query = getClaimQuery() + 
                      'WHERE Claim_Type__c = :claimType ' +
                      'ORDER BY Created_Date__c DESC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims with pending payments
     * @return List of approved claims with pending payments
     */
    public static List<Claim__c> getClaimsWithPendingPayments() {
        String query = getClaimQuery() + 
                      'WHERE Status__c = \'Approved\' ' +
                      'AND Payment_Status__c = \'Pending\' ' +
                      'ORDER BY Approved_Date__c ASC';
        
        return Database.query(query);
    }
    
    /**
     * @description Get claims for bulk processing
     * @param batchSize Maximum number of claims to return
     * @return List of claims ready for processing
     */
    public static List<Claim__c> getClaimsForBulkProcessing(Integer batchSize) {
        String query = getClaimQuery() + 
                      'WHERE Status__c = \'Submitted\' ' +
                      'ORDER BY Created_Date__c ASC ' +
                      'LIMIT :batchSize';
        
        return Database.query(query);
    }
    
    /**
     * @description Get single claim by ID with all related data
     * @param claimId The claim ID
     * @return Single claim record or null if not found
     */
    public static Claim__c getClaimById(Id claimId) {
        List<Claim__c> claims = getClaimsByIds(new List<Id>{claimId});
        return claims.isEmpty() ? null : claims[0];
    }
    
    /**
     * @description Check if claim exists
     * @param claimId The claim ID to check
     * @return True if claim exists, false otherwise
     */
    public static Boolean claimExists(Id claimId) {
        return [SELECT COUNT() FROM Claim__c WHERE Id = :claimId] > 0;
    }
    
    /**
     * @description Get claim count by status
     * @param status The status to count
     * @return Number of claims with the specified status
     */
    public static Integer getClaimCountByStatus(String status) {
        return [SELECT COUNT() FROM Claim__c WHERE Status__c = :status];
    }
    
    /**
     * @description Get total claim amount by status
     * @param status The status to sum
     * @return Total amount of claims with the specified status
     */
    public static Decimal getTotalClaimAmountByStatus(String status) {
        AggregateResult result = [
            SELECT SUM(Claim_Amount__c) totalAmount 
            FROM Claim__c 
            WHERE Status__c = :status
        ];
        
        return (Decimal) result.get('totalAmount');
    }
}

/**
 * KEY IMPROVEMENTS OVER GOD CLASS:
 * 
 * 1. CENTRALIZED DATA ACCESS
 *    - All SOQL queries in one place
 *    - Consistent query patterns
 *    - Easy to optimize and maintain
 * 
 * 2. PERFORMANCE OPTIMIZATION
 *    - Single query with all related data
 *    - No SOQL in loops
 *    - Efficient bulk operations
 * 
 * 3. SECURITY ENFORCEMENT
 *    - 'with sharing' ensures proper data access
 *    - All queries go through this layer
 *    - Consistent security model
 * 
 * 4. TESTABILITY
 *    - Easy to mock for unit tests
 *    - Isolated data access logic
 *    - Clear separation of concerns
 * 
 * 5. MAINTAINABILITY
 *    - Single place to modify queries
 *    - Clear, descriptive method names
 *    - Consistent error handling
 * 
 * 6. REUSABILITY
 *    - Multiple methods for different use cases
 *    - Flexible query parameters
 *    - Can be used by any service layer
 * 
 * This is just the first step in our transformation!
 */

