/**
 * @description STRATEGY PATTERN - Step 5 of our transformation
 * 
 * The Strategy pattern defines a family of algorithms, encapsulates each one,
 * and makes them interchangeable. Think of it as having specialized chefs
 * for different types of cuisine - each knows exactly how to handle their specialty.
 * 
 * Benefits of Strategy Pattern:
 * - Easy to add new claim processing strategies
 * - Each strategy is focused on one claim type
 * - Strategies are interchangeable
 * - Easy to test individual strategies
 * - Follows Open/Closed Principle (open for extension, closed for modification)
 * 
 * This replaces the scattered claim type logic from our God Class
 */
public interface IClaimProcessingStrategy {
    
    /**
     * @description Process a claim using this strategy
     * @param claim The claim to process
     * @return Processing result
     */
    ClaimProcessingResult processClaim(Claim__c claim);
    
    /**
     * @description Validate a claim using this strategy
     * @param claim The claim to validate
     * @return Validation result
     */
    ClaimValidationResult validateClaim(Claim__c claim);
    
    /**
     * @description Get the claim type this strategy handles
     * @return The claim type (Auto, Health, Home)
     */
    String getClaimType();
    
    /**
     * @description Calculate processing fee for this strategy
     * @param claim The claim to calculate fee for
     * @return The processing fee amount
     */
    Decimal calculateProcessingFee(Claim__c claim);
    
    /**
     * @description Get required documents for this strategy
     * @return List of required document types
     */
    List<String> getRequiredDocuments();
    
    /**
     * @description Check if claim requires special handling
     * @param claim The claim to check
     * @return True if special handling is required
     */
    Boolean requiresSpecialHandling(Claim__c claim);
}

