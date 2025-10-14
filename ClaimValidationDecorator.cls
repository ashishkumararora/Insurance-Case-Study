/**
 * @description Base Decorator Class - The foundation for all validation decorators
 * This is the "frosting layer" in our decorating analogy
 */
public abstract class ClaimValidationDecorator implements IClaimValidator {
    
    protected IClaimValidator validator;
    
    /**
     * @description Constructor
     * @param validator The validator to decorate
     */
    public ClaimValidationDecorator(IClaimValidator validator) {
        this.validator = validator;
    }
    
    /**
     * @description Validate by delegating to the wrapped validator first
     * @param claim The claim to validate
     * @return Validation result
     */
    public ClaimValidationResult validate(Claim__c claim) {
        // First validate using the wrapped validator
        ClaimValidationResult result = validator.validate(claim);
        
        // If the wrapped validator found errors, don't continue
        if (!result.isValid) {
            return result;
        }
        
        // Add our own validation logic
        return performValidation(claim, result);
    }
    
    /**
     * @description Perform the specific validation for this decorator
     * @param claim The claim to validate
     * @param result The existing validation result
     * @return Updated validation result
     */
    protected abstract ClaimValidationResult performValidation(Claim__c claim, ClaimValidationResult result);
    
    /**
     * @description Get the validator name
     * @return The name of this validator
     */
    public abstract String getValidatorName();
}

