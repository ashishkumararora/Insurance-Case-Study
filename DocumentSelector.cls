/**
 * @description Document Selector - Handles all document-related data access
 * Part of our Selector layer transformation
 */
public with sharing class DocumentSelector {
    
    /**
     * @description Get documents by claim ID
     * @param claimId The claim ID
     * @return List of documents for the claim
     */
    public static List<Document__c> getDocumentsByClaimId(Id claimId) {
        return [
            SELECT Id, Name, Document_Type__c, File_URL__c, Upload_Date__c
            FROM Document__c 
            WHERE Claim__c = :claimId 
            ORDER BY Upload_Date__c DESC
        ];
    }
    
    /**
     * @description Get documents by claim IDs (bulk operation)
     * @param claimIds List of claim IDs
     * @return List of documents for the claims
     */
    public static List<Document__c> getDocumentsByClaimIds(List<Id> claimIds) {
        if (claimIds.isEmpty()) {
            return new List<Document__c>();
        }
        
        return [
            SELECT Id, Name, Document_Type__c, File_URL__c, Upload_Date__c, Claim__c
            FROM Document__c 
            WHERE Claim__c IN :claimIds 
            ORDER BY Claim__c, Upload_Date__c DESC
        ];
    }
    
    /**
     * @description Get documents by type for a claim
     * @param claimId The claim ID
     * @param documentType The document type
     * @return List of documents of the specified type
     */
    public static List<Document__c> getDocumentsByType(Id claimId, String documentType) {
        return [
            SELECT Id, Name, Document_Type__c, File_URL__c, Upload_Date__c
            FROM Document__c 
            WHERE Claim__c = :claimId 
            AND Document_Type__c = :documentType
            ORDER BY Upload_Date__c DESC
        ];
    }
    
    /**
     * @description Check if required document exists for claim
     * @param claimId The claim ID
     * @param documentType The required document type
     * @return True if document exists, false otherwise
     */
    public static Boolean hasRequiredDocument(Id claimId, String documentType) {
        return [
            SELECT COUNT() 
            FROM Document__c 
            WHERE Claim__c = :claimId 
            AND Document_Type__c = :documentType
        ] > 0;
    }
    
    /**
     * @description Get all required documents for multiple claims
     * @param claimIds List of claim IDs
     * @param documentTypes List of required document types
     * @return Map of claim ID to list of existing document types
     */
    public static Map<Id, Set<String>> getExistingDocumentTypesByClaim(List<Id> claimIds, List<String> documentTypes) {
        Map<Id, Set<String>> result = new Map<Id, Set<String>>();
        
        // Initialize result map
        for (Id claimId : claimIds) {
            result.put(claimId, new Set<String>());
        }
        
        // Query existing documents
        List<Document__c> documents = [
            SELECT Claim__c, Document_Type__c
            FROM Document__c 
            WHERE Claim__c IN :claimIds 
            AND Document_Type__c IN :documentTypes
        ];
        
        // Build result map
        for (Document__c doc : documents) {
            result.get(doc.Claim__c).add(doc.Document_Type__c);
        }
        
        return result;
    }
}

