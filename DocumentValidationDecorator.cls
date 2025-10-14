/**
 * @description Document Validation Decorator - Validates required documents
 * This is the "sprinkles layer" in our decorating analogy
 */
public with sharing class DocumentValidationDecorator extends ClaimValidationDecorator {
    
    public DocumentValidationDecorator(IClaimValidator validator) {
        super(validator);
    }
    
    /**
     * @description Validate required documents
     * @param claim The claim to validate
     * @param result The existing validation result
     * @return Updated validation result
     */
    protected override ClaimValidationResult performValidation(Claim__c claim, ClaimValidationResult result) {
        // Get the appropriate strategy to determine required documents
        IClaimProcessingStrategy strategy = ClaimProcessingStrategyFactory.getStrategy(claim.Claim_Type__c);
        List<String> requiredDocuments = strategy.getRequiredDocuments();
        
        // Check for each required document
        for (String documentType : requiredDocuments) {
            if (!DocumentSelector.hasRequiredDocument(claim.Id, documentType)) {
                result.addError('Required document missing: ' + documentType);
            }
        }
        
        return result;
    }
    
    /**
     * @description Get the validator name
     * @return 'Document Validation Decorator'
     */
    public override String getValidatorName() {
        return 'Document Validation Decorator';
    }
}










