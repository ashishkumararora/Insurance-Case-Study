/**
 * @description DECORATOR PATTERN - Step 6 of our transformation
 * 
 * The Decorator pattern allows behavior to be added to objects dynamically.
 * Think of it as decorating a cake - you start with the base cake, then add layers
 * like frosting, sprinkles, candles. Each layer adds something without changing the core cake.
 * 
 * Benefits of Decorator Pattern:
 * - Add validation layers without modifying existing code
 * - Compose validation chains flexibly
 * - Each decorator has a single responsibility
 * - Easy to add/remove validation steps
 * - Follows Open/Closed Principle
 * 
 * This replaces the mixed validation logic from our God Class
 */
public interface IClaimValidator {
    
    /**
     * @description Validate a claim
     * @param claim The claim to validate
     * @return Validation result
     */
    ClaimValidationResult validate(Claim__c claim);
    
    /**
     * @description Get the validator name
     * @return The name of this validator
     */
    String getValidatorName();
}

