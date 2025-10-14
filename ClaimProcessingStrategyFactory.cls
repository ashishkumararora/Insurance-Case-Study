/**
 * @description Strategy Factory - Creates appropriate strategy instances
 * Part of our Strategy pattern implementation
 */
public with sharing class ClaimProcessingStrategyFactory {
    
    // Cache for strategy instances
    private static Map<String, IClaimProcessingStrategy> strategyCache = new Map<String, IClaimProcessingStrategy>();
    
    /**
     * @description Get the appropriate strategy for a claim type
     * @param claimType The type of claim (Auto, Health, Home)
     * @return The appropriate strategy instance
     */
    public static IClaimProcessingStrategy getStrategy(String claimType) {
        if (String.isBlank(claimType)) {
            throw new IllegalArgumentException('Claim type cannot be null or blank');
        }
        
        // Check cache first
        if (strategyCache.containsKey(claimType)) {
            return strategyCache.get(claimType);
        }
        
        // Create new strategy instance
        IClaimProcessingStrategy strategy = createStrategy(claimType);
        
        // Cache the strategy
        strategyCache.put(claimType, strategy);
        
        return strategy;
    }
    
    /**
     * @description Create a new strategy instance
     * @param claimType The type of claim
     * @return The strategy instance
     */
    private static IClaimProcessingStrategy createStrategy(String claimType) {
        switch on claimType {
            when 'Auto' {
                return new AutoClaimStrategy();
            }
            when 'Health' {
                return new HealthClaimStrategy();
            }
            when 'Home' {
                return new HomeClaimStrategy();
            }
            when else {
                throw new IllegalArgumentException('Unsupported claim type: ' + claimType);
            }
        }
    }
    
    /**
     * @description Get all available claim types
     * @return List of supported claim types
     */
    public static List<String> getSupportedClaimTypes() {
        return new List<String>{
            'Auto',
            'Health',
            'Home'
        };
    }
    
    /**
     * @description Check if a claim type is supported
     * @param claimType The claim type to check
     * @return True if supported, false otherwise
     */
    public static Boolean isClaimTypeSupported(String claimType) {
        return getSupportedClaimTypes().contains(claimType);
    }
    
    /**
     * @description Clear strategy cache (useful for testing)
     */
    @TestVisible
    public static void clearCache() {
        strategyCache.clear();
    }
    
    /**
     * @description Get cache size (useful for testing)
     * @return Number of cached strategies
     */
    @TestVisible
    public static Integer getCacheSize() {
        return strategyCache.size();
    }
}

