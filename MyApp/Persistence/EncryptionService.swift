import Foundation

/// Encryption/Decryption utilities for sensitive data
final class EncryptionService: Sendable {
    static let shared = EncryptionService()
    
    private init() {}
    
    /// Simple XOR encryption for light obfuscation
    /// Note: For production, use proper encryption (CryptoKit)
    func encrypt(data: Data, key: String) -> Data? {
        let keyBytes = key.utf8
        var encrypted = data
        
        for i in 0..<encrypted.count {
            encrypted[i] = encrypted[i] ^ UInt8(keyBytes.first ?? 0)
        }
        
        return encrypted
    }
    
    /// Simple XOR decryption
    func decrypt(data: Data, key: String) -> Data? {
        let keyBytes = key.utf8
        var decrypted = data
        
        for i in 0..<decrypted.count {
            decrypted[i] = decrypted[i] ^ UInt8(keyBytes.first ?? 0)
        }
        
        return decrypted
    }
}

/// Secure session manager
@MainActor
final class SessionManager {
    static let shared = SessionManager()
    
    private let keychainService = KeychainStorageService.shared
    private let preferencesService = PreferencesService.shared
    private let cacheService = CacheStorageService.shared
    
    private(set) var isSessionValid = false
    private var sessionExpiryDate: Date?
    
    private init() {
        loadSessionState()
    }
    
    // MARK: - Session Management
    
    func createSession(with token: String, expiryDate: Date? = nil) throws {
        try keychainService.storeAuthToken(token)
        self.sessionExpiryDate = expiryDate ?? Date().addingTimeInterval(24 * 3600) // 24 hours
        self.isSessionValid = true
        
        // Save expiry date
        try preferencesService.set(sessionExpiryDate, forKey: "sessionExpiry")
    }
    
    func invalidateSession() throws {
        try keychainService.deleteAuthToken()
        try preferencesService.remove(forKey: "sessionExpiry")
        self.isSessionValid = false
        self.sessionExpiryDate = nil
    }
    
    func refreshSession(with newToken: String) throws {
        try keychainService.storeAuthToken(newToken)
        self.sessionExpiryDate = Date().addingTimeInterval(24 * 3600)
        try preferencesService.set(sessionExpiryDate, forKey: "sessionExpiry")
    }
    
    func isSessionExpired() -> Bool {
        guard let expiryDate = sessionExpiryDate else { return true }
        return Date() > expiryDate
    }
    
    func getCurrentToken() -> String? {
        keychainService.retrieveAuthToken()
    }
    
    // MARK: - Private Methods
    
    private func loadSessionState() {
        if let token = keychainService.retrieveAuthToken(), !token.isEmpty {
            isSessionValid = true
        }
    }
}

/// Data protection manager
final class DataProtectionService: @unchecked Sendable {
    static let shared = DataProtectionService()
    
    private let fileManager = FileManager.default
    
    private init() {}
    
    /// Protect file with encryption attributes
    func protectFile(at url: URL) throws {
        var attributes = try fileManager.attributesOfItem(atPath: url.path)
        attributes[FileAttributeKey.protectionKey] = FileProtectionType.complete
        try fileManager.setAttributes(attributes, ofItemAtPath: url.path)
    }
    
    /// Get protection level of file
    func getProtectionLevel(at url: URL) throws -> FileProtectionType? {
        let attributes = try fileManager.attributesOfItem(atPath: url.path)
        return attributes[FileAttributeKey.protectionKey] as? FileProtectionType
    }
    
    /// Securely delete file
    func securelyDelete(at url: URL) throws {
        // Overwrite file before deletion
        if var data = try? Data(contentsOf: url) {
            for i in 0..<data.count {
                data[i] = 0 // Overwrite with zeros
            }
            try data.write(to: url)
        }
        
        try fileManager.removeItem(at: url)
    }
}
