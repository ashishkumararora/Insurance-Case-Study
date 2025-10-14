>/**
 * @description Audit Service - Handles all audit logging operations
 * Part of our Service layer transformation
 */
public with sharing class AuditService {
    
    /**
     * @description Log claim processing
     * @param claims List of claims that were processed
     */
    public static void logClaimProcessing(List<Claim__c> claims) {
        List<Audit_Log__c> auditLogs = new List<Audit_Log__c>();
        
        for (Claim__c claim : claims) {
            Audit_Log__c log = new Audit_Log__c();
            log.Claim__c = claim.Id;
            log.Action__c = 'Processed';
            log.User__c = UserInfo.getUserId();
            log.Timestamp__c = System.now();
            log.Details__c = 'Claim processed with status: ' + claim.Status__c;
            auditLogs.add(log);
        }
        
        if (!auditLogs.isEmpty()) {
            try {
                insert auditLogs;
            } catch (Exception e) {
                System.debug('Error inserting audit logs: ' + e.getMessage());
            }
        }
    }
    
    /**
     * @description Log claim approval
     * @param claims List of claims that were approved
     */
    public static void logClaimApproval(List<Claim__c> claims) {
        List<Audit_Log__c> auditLogs = new List<Audit_Log__c>();
        
        for (Claim__c claim : claims) {
            Audit_Log__c log = new Audit_Log__c();
            log.Claim__c = claim.Id;
            log.Action__c = 'Approved';
            log.User__c = UserInfo.getUserId();
            log.Timestamp__c = System.now();
            log.Details__c = 'Claim approved by manager';
            auditLogs.add(log);
        }
        
        if (!auditLogs.isEmpty()) {
            try {
                insert auditLogs;
            } catch (Exception e) {
                System.debug('Error inserting approval audit logs: ' + e.getMessage());
            }
        }
    }
    
    /**
     * @description Log claim rejection
     * @param claims List of claims that were rejected
     */
    public static void logClaimRejection(List<Claim__c> claims) {
        List<Audit_Log__c> auditLogs = new List<Audit_Log__c>();
        
        for (Claim__c claim : claims) {
            Audit_Log__c log = new Audit_Log__c();
            log.Claim__c = claim.Id;
            log.Action__c = 'Rejected';
            log.User__c = UserInfo.getUserId();
            log.Timestamp__c = System.now();
            log.Details__c = 'Claim rejected. Reason: ' + claim.Rejection_Reason__c;
            auditLogs.add(log);
        }
        
        if (!auditLogs.isEmpty()) {
            try {
                insert auditLogs;
            } catch (Exception e) {
                System.debug('Error inserting rejection audit logs: ' + e.getMessage());
            }
        }
    }
    
    /**
     * @description Log status change
     * @param claimId The claim ID
     * @param oldStatus The old status
     * @param newStatus The new status
     * @param reason The reason for the change
     */
    public static void logStatusChange(Id claimId, String oldStatus, String newStatus, String reason) {
        Audit_Log__c log = new Audit_Log__c();
        log.Claim__c = claimId;
        log.Action__c = 'Status Updated';
        log.User__c = UserInfo.getUserId();
        log.Timestamp__c = System.now();
        log.Details__c = 'Status changed from ' + oldStatus + ' to ' + newStatus + '. Reason: ' + reason;
        
        try {
            insert log;
        } catch (Exception e) {
            System.debug('Error inserting status change audit log: ' + e.getMessage());
        }
    }
}



