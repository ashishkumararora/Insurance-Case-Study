/**
 * @description Validator Factory - Creates validation chains using decorators
 * Part of our Decorator pattern implementation
 */
public with sharing class ClaimValidatorFactory {
    
    // Cache for validator instances
    private static Map<String, IClaimValidator> validatorCache = new Map<String, IClaimValidator>();
    
    /**
     * @description Get the standard validation chain
     * @return The complete validation chain
     */
    public static IClaimValidator getStandardValidator() {
        String cacheKey = 'standard';
        
        // Check cache first
        if (validatorCache.containsKey(cacheKey)) {
            return validatorCache.get(cacheKey);
        }
        
        // Create validation chain
        IClaimValidator validator = new BaseClaimValidator();
        validator = new DocumentValidationDecorator(validator);
        validator = new FraudDetectionDecorator(validator);
        validator = new ComplianceValidationDecorator(validator);
        
        // Cache the validator
        validatorCache.put(cacheKey, validator);
        
        return validator;
    }
    
    /**
     * @description Get a basic validation chain (without fraud detection)
     * @return Basic validation chain
     */
    public static IClaimValidator getBasicValidator() {
        String cacheKey = 'basic';
        
        // Check cache first
        if (validatorCache.containsKey(cacheKey)) {
            return validatorCache.get(cacheKey);
        }
        
        // Create basic validation chain
        IClaimValidator validator = new BaseClaimValidator();
        validator = new DocumentValidationDecorator(validator);
        validator = new ComplianceValidationDecorator(validator);
        
        // Cache the validator
        validatorCache.put(cacheKey, validator);
        
        return validator;
    }
    
    /**
     * @description Get a high-security validation chain (with additional fraud detection)
     * @return High-security validation chain
     */
    public static IClaimValidator getHighSecurityValidator() {
        String cacheKey = 'high_security';
        
        // Check cache first
        if (validatorCache.containsKey(cacheKey)) {
            return validatorCache.get(cacheKey);
        }
        
        // Create high-security validation chain
        IClaimValidator validator = new BaseClaimValidator();
        validator = new DocumentValidationDecorator(validator);
        validator = new FraudDetectionDecorator(validator);
        validator = new ComplianceValidationDecorator(validator);
        // Could add additional security decorators here
        
        // Cache the validator
        validatorCache.put(cacheKey, validator);
        
        return validator;
    }
    
    /**
     * @description Get a custom validation chain
     * @param includeFraudDetection Whether to include fraud detection
     * @param includeComplianceCheck Whether to include compliance check
     * @return Custom validation chain
     */
    public static IClaimValidator getCustomValidator(Boolean includeFraudDetection, Boolean includeComplianceCheck) {
        String cacheKey = 'custom_' + includeFraudDetection + '_' + includeComplianceCheck;
        
        // Check cache first
        if (validatorCache.containsKey(cacheKey)) {
            return validatorCache.get(cacheKey);
        }
        
        // Create custom validation chain
        IClaimValidator validator = new BaseClaimValidator();
        validator = new DocumentValidationDecorator(validator);
        
        if (includeFraudDetection) {
            validator = new FraudDetectionDecorator(validator);
        }
        
        if (includeComplianceCheck) {
            validator = new ComplianceValidationDecorator(validator);
        }
        
        // Cache the validator
        validatorCache.put(cacheKey, validator);
        
        return validator;
    }
    
    /**
     * @description Get validation chain for a specific claim type
     * @param claimType The claim type
     * @return Validation chain for the claim type
     */
    public static IClaimValidator getValidatorForClaimType(String claimType) {
        String cacheKey = 'claim_type_' + claimType;
        
        // Check cache first
        if (validatorCache.containsKey(cacheKey)) {
            return validatorCache.get(cacheKey);
        }
        
        // Create validation chain based on claim type
        IClaimValidator validator = new BaseClaimValidator();
        validator = new DocumentValidationDecorator(validator);
        
        // Health claims need extra compliance checks
        if (claimType == 'Health') {
            validator = new ComplianceValidationDecorator(validator);
        }
        
        // Auto claims need fraud detection
        if (claimType == 'Auto') {
            validator = new FraudDetectionDecorator(validator);
        }
        
        // Home claims need both
        if (claimType == 'Home') {
            validator = new FraudDetectionDecorator(validator);
            validator = new ComplianceValidationDecorator(validator);
        }
        
        // Cache the validator
        validatorCache.put(cacheKey, validator);
        
        return validator;
    }
    
    /**
     * @description Clear validator cache (useful for testing)
     */
    @TestVisible
    public static void clearCache() {
        validatorCache.clear();
    }
    
    /**
     * @description Get cache size (useful for testing)
     * @return Number of cached validators
     */
    @TestVisible
    public static Integer getCacheSize() {
        return validatorCache.size();
    }
}










