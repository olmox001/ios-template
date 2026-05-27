import Foundation
import Observation

/// Authentication service
@Observable
@MainActor
final class AuthenticationService {
    static let shared = AuthenticationService()
    
    private(set) var currentUser: User?
    private(set) var isAuthenticated = false
    var authToken: String?
    
    private let keychainService = KeychainService.shared
    
    private init() {
        loadStoredCredentials()
    }
    
    func login(email: String, password: String) async throws {
        // Call auth endpoint
        let token = try await performLogin(email: email, password: password)
        self.authToken = token
        try keychainService.store(token: token)
        self.isAuthenticated = true
    }
    
    func logout() throws {
        try keychainService.deleteToken()
        self.authToken = nil
        self.currentUser = nil
        self.isAuthenticated = false
    }
    
    func refreshToken() async throws {
        guard let token = authToken else { throw AuthError.noToken }
        let newToken = try await performRefresh(token: token)
        self.authToken = newToken
        try keychainService.store(token: newToken)
    }
    
    private func loadStoredCredentials() {
        if let token = keychainService.retrieveToken() {
            self.authToken = token
            self.isAuthenticated = true
        }
    }
    
    private func performLogin(email: String, password: String) async throws -> String {
        // Implementation here
        return ""
    }
    
    private func performRefresh(token: String) async throws -> String {
        // Implementation here
        return ""
    }
}

/// Keychain service for secure credential storage
final class KeychainService: Sendable {
    static let shared = KeychainService()
    
    enum KeychainError: LocalizedError {
        case saveFailed
        case deleteFailed
        
        var errorDescription: String? {
            switch self {
            case .saveFailed:
                return "Failed to save to keychain"
            case .deleteFailed:
                return "Failed to delete from keychain"
            }
        }
    }
    
    private let service = "com.mycompany.myapp"
    private let account = "authToken"
    
    func store(token: String) throws {
        let data = token.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw KeychainError.saveFailed
        }
    }
    
    func retrieveToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        
        return String(data: data, encoding: .utf8)
    }
    
    func deleteToken() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deleteFailed
        }
    }
}

enum AuthError: LocalizedError {
    case noToken
    case invalidCredentials
    case refreshFailed
    
    var errorDescription: String? {
        switch self {
        case .noToken:
            return "No authentication token found"
        case .invalidCredentials:
            return "Invalid credentials"
        case .refreshFailed:
            return "Token refresh failed"
        }
    }
}


