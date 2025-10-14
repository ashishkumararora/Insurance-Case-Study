/**
 * @description SINGLETON PATTERN - Step 3 of our transformation
 * 
 * The Singleton pattern ensures there's only one instance of the configuration class.
 * Think of it as the "master chef" in a restaurant - everyone goes to them for the recipes.
 * 
 * Benefits of Singleton Pattern:
 * - Single source of truth for configuration
 * - Consistent business rules across the application
 * - Easy to modify configuration in one place
 * - Memory efficient (only one instance)
 * - Thread-safe access to configuration
 * 
 * This replaces the scattered static variables from our God Class
 */
public with sharing class ClaimConfiguration {
    
    // Singleton instance
    private static ClaimConfiguration instance;
    
    // Configuration values - these would typically come from Custom Metadata or Custom Settings
    private Decimal highValueThreshold;
    private Decimal autoClaimThreshold;
    private Decimal baseProcessingFee;
    private Decimal autoProcessingFee;
    private Decimal healthProcessingFee;
    private Decimal homeProcessingFee;
    private Decimal processingFeePercentage;
    private Integer batchSize;
    private Integer maxRetryAttempts;
    private Boolean enableFraudDetection;
    private Boolean enableComplianceCheck;
    
    /**
     * @description Private constructor to prevent direct instantiation
     */
    private ClaimConfiguration() {
        loadConfiguration();
    }
    
    /**
     * @description Get the singleton instance
     * @return The single instance of ClaimConfiguration
     */
    public static ClaimConfiguration getInstance() {
        if (instance == null) {
            instance = new ClaimConfiguration();
        }
        return instance;
    }
    
    /**
     * @description Load configuration values
     * In a real implementation, these would come from Custom Metadata Types
     */
    private void loadConfiguration() {
        // Default values - in production, these would come from Custom Metadata
        this.highValueThreshold = 10000;
        this.autoClaimThreshold = 5000;
        this.baseProcessingFee = 50;
        this.autoProcessingFee = 75;
        this.healthProcessingFee = 100;
        this.homeProcessingFee = 60;
        this.processingFeePercentage = 0.02; // 2%
        this.batchSize = 200;
        this.maxRetryAttempts = 3;
        this.enableFraudDetection = true;
        this.enableComplianceCheck = true;
        
        // In production, you might load from Custom Metadata like this:
        // loadFromCustomMetadata();
    }
    
    /**
     * @description Load configuration from Custom Metadata
     * This is how you would do it in production
     */
    private void loadFromCustomMetadata() {
        try {
            // Example of loading from Custom Metadata
            // Claim_Configuration__mdt config = [
            //     SELECT High_Value_Threshold__c, Auto_Claim_Threshold__c,
            //            Base_Processing_Fee__c, Processing_Fee_Percentage__c
            //     FROM Claim_Configuration__mdt 
            //     WHERE DeveloperName = 'Default'
            //     LIMIT 1
            // ];
            // 
            // this.highValueThreshold = config.High_Value_Threshold__c;
            // this.autoClaimThreshold = config.Auto_Claim_Threshold__c;
            // this.baseProcessingFee = config.Base_Processing_Fee__c;
            // this.processingFeePercentage = config.Processing_Fee_Percentage__c;
        } catch (Exception e) {
            System.debug('Error loading configuration from Custom Metadata: ' + e.getMessage());
            // Use default values if Custom Metadata fails
        }
    }
    
    // Getter methods for configuration values
    
    /**
     * @description Get high value threshold
     * @return The threshold amount for high-value claims
     */
    public Decimal getHighValueThreshold() {
        return this.highValueThreshold;
    }
    
    /**
     * @description Get auto claim threshold
     * @return The threshold amount for auto claims requiring police report
     */
    public Decimal getAutoClaimThreshold() {
        return this.autoClaimThreshold;
    }
    
    /**
     * @description Get base processing fee
     * @return The base processing fee amount
     */
    public Decimal getBaseProcessingFee() {
        return this.baseProcessingFee;
    }
    
    /**
     * @description Get auto processing fee
     * @return The processing fee for auto claims
     */
    public Decimal getAutoProcessingFee() {
        return this.autoProcessingFee;
    }
    
    /**
     * @description Get health processing fee
     * @return The processing fee for health claims
     */
    public Decimal getHealthProcessingFee() {
        return this.healthProcessingFee;
    }
    
    /**
     * @description Get home processing fee
     * @return The processing fee for home claims
     */
    public Decimal getHomeProcessingFee() {
        return this.homeProcessingFee;
    }
    
    /**
     * @description Get processing fee percentage
     * @return The percentage of claim amount as processing fee
     */
    public Decimal getProcessingFeePercentage() {
        return this.processingFeePercentage;
    }
    
    /**
     * @description Get batch size for bulk operations
     * @return The number of records to process in a batch
     */
    public Integer getBatchSize() {
        return this.batchSize;
    }
    
    /**
     * @description Get maximum retry attempts
     * @return The maximum number of retry attempts for failed operations
     */
    public Integer getMaxRetryAttempts() {
        return this.maxRetryAttempts;
    }
    
    /**
     * @description Check if fraud detection is enabled
     * @return True if fraud detection is enabled
     */
    public Boolean isFraudDetectionEnabled() {
        return this.enableFraudDetection;
    }
    
    /**
     * @description Check if compliance check is enabled
     * @return True if compliance check is enabled
     */
    public Boolean isComplianceCheckEnabled() {
        return this.enableComplianceCheck;
    }
    
    /**
     * @description Get configuration summary
     * @return String summary of all configuration values
     */
    public String getConfigurationSummary() {
        return 'High Value Threshold: $' + this.highValueThreshold + 
               ', Auto Claim Threshold: $' + this.autoClaimThreshold +
               ', Base Processing Fee: $' + this.baseProcessingFee +
               ', Processing Fee Percentage: ' + (this.processingFeePercentage * 100) + '%' +
               ', Batch Size: ' + this.batchSize +
               ', Fraud Detection: ' + this.enableFraudDetection +
               ', Compliance Check: ' + this.enableComplianceCheck;
    }
    
    /**
     * @description Reset singleton instance (useful for testing)
     * This method should only be used in test classes
     */
    @TestVisible
    public static void resetInstance() {
        instance = null;
    }
    
    /**
     * @description Update configuration values (useful for testing)
     * This method should only be used in test classes
     */
    @TestVisible
    public void updateConfiguration(Decimal highValueThreshold, Decimal autoClaimThreshold) {
        this.highValueThreshold = highValueThreshold;
        this.autoClaimThreshold = autoClaimThreshold;
    }
}

/**
 * KEY IMPROVEMENTS OVER GOD CLASS:
 * 
 * 1. SINGLE SOURCE OF TRUTH
 *    - All configuration in one place
 *    - Consistent values across the application
 *    - Easy to modify configuration
 * 
 * 2. MEMORY EFFICIENCY
 *    - Only one instance in memory
 *    - Shared across all operations
 *    - No duplicate configuration objects
 * 
 * 3. THREAD SAFETY
 *    - Safe to access from multiple contexts
 *    - No race conditions
 *    - Consistent behavior
 * 
 * 4. FLEXIBILITY
 *    - Easy to change configuration
 *    - Can load from Custom Metadata
 *    - Environment-specific configuration
 * 
 * 5. TESTABILITY
 *    - Easy to mock for testing
 *    - Can reset instance for tests
 *    - Can update configuration for tests
 * 
 * 6. MAINTAINABILITY
 *    - Clear configuration management
 *    - Easy to add new configuration values
 *    - Centralized configuration logic
 * 
 * This is step 3 in our transformation!
 */

