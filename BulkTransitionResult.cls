/**
 * @description Result class for bulk transitions
 */
public class BulkTransitionResult {
    public Boolean success;
    public List<TransitionInfo> successfulTransitions;
    public List<FailedTransition> failedTransitions;
    public List<String> errors;
    public Integer updatedCount;
    
    public BulkTransitionResult() {
        this.success = false;
        this.successfulTransitions = new List<TransitionInfo>();
        this.failedTransitions = new List<FailedTransition>();
        this.errors = new List<String>();
        this.updatedCount = 0;
    }
    
    public void setSuccess(Boolean success) {
        this.success = success;
    }
    
    public Boolean isSuccess() {
        return this.success;
    }
    
    public void setUpdatedCount(Integer count) {
        this.updatedCount = count;
    }
    
    public void addSuccessfulTransition(Claim__c claim, String fromStatus, String toStatus) {
        TransitionInfo info = new TransitionInfo();
        info.claim = claim;
        info.fromStatus = fromStatus;
        info.toStatus = toStatus;
        this.successfulTransitions.add(info);
    }
    
    public void addFailedTransition(Claim__c claim, String errorMessage) {
        FailedTransition failed = new FailedTransition();
        failed.claim = claim;
        failed.errorMessage = errorMessage;
        this.failedTransitions.add(failed);
    }
    
    public void addError(String error) {
        this.errors.add(error);
    }
    
    public Boolean hasErrors() {
        return !this.errors.isEmpty() || !this.failedTransitions.isEmpty();
    }
    
    public String getErrorSummary() {
        List<String> allErrors = new List<String>();
        allErrors.addAll(this.errors);
        
        for (FailedTransition failed : this.failedTransitions) {
            allErrors.add('Claim ' + failed.claim.Name + ': ' + failed.errorMessage);
        }
        
        return String.join(allErrors, '; ');
    }
    
    public Integer getTotalProcessed() {
        return this.successfulTransitions.size() + this.failedTransitions.size();
    }
    
    public Integer getSuccessCount() {
        return this.successfulTransitions.size();
    }
    
    public Integer getFailureCount() {
        return this.failedTransitions.size();
    }
    
    /**
     * @description Inner class for transition information
     */
    public class TransitionInfo {
        public Claim__c claim;
        public String fromStatus;
        public String toStatus;
    }
    
    /**
     * @description Inner class for failed transitions
     */
    public class FailedTransition {
        public Claim__c claim;
        public String errorMessage;
    }
}



