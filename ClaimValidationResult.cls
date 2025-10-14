/**
 * @description Validation result class for claim validation
 */
public class ClaimValidationResult {
    public Claim__c claim;
    public Boolean isValid;
    public List<String> errors;
    
    public ClaimValidationResult(Claim__c claim) {
        this.claim = claim;
        this.isValid = true;
        this.errors = new List<String>();
    }
    
    public void addError(String error) {
        this.isValid = false;
        this.errors.add(error);
    }
    
    public Boolean hasErrors() {
        return !this.errors.isEmpty();
    }
    
    public String getErrorSummary() {
        return String.join(this.errors, '; ');
    }
}



