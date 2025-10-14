/**
 * @description Processing result class for claim operations
 */
public class ClaimProcessingResult {
    public Boolean success;
    public Integer processedCount;
    public Integer rejectedCount;
    public Integer updatedCount;
    public List<String> errors;
    
    public ClaimProcessingResult() {
        this.success = false;
        this.processedCount = 0;
        this.rejectedCount = 0;
        this.updatedCount = 0;
        this.errors = new List<String>();
    }
    
    public void setSuccess(Boolean success) {
        this.success = success;
    }
    
    public Boolean isSuccess() {
        return this.success;
    }
    
    public void setProcessedCount(Integer count) {
        this.processedCount = count;
    }
    
    public void setRejectedCount(Integer count) {
        this.rejectedCount = count;
    }
    
    public void setUpdatedCount(Integer count) {
        this.updatedCount = count;
    }
    
    public void addError(String error) {
        this.errors.add(error);
    }
    
    public Boolean hasErrors() {
        return !this.errors.isEmpty();
    }
    
    public String getErrorSummary() {
        return String.join(this.errors, '; ');
    }
    
    public void mergeResults(ClaimProcessingResult other) {
        this.processedCount += other.processedCount;
        this.rejectedCount += other.rejectedCount;
        this.updatedCount += other.updatedCount;
        this.errors.addAll(other.errors);
    }
}
