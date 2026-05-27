import Foundation
import Security

/// Secure credential storage using Keychain
final class KeychainStorageService: Sendable {
    static let shared = KeychainStorageService()
    
    enum KeychainError: LocalizedError {
        case saveFailed(OSStatus)
        case retrieveFailed(OSStatus)
        case deleteFailed(OSStatus)
        case encodingFailed
        case decodingFailed
        
        var errorDescription: String? {
            switch self {
            case .saveFailed(let status):
                return "Failed to save to keychain (status: \(status))"
            case .retrieveFailed(let status):
                return "Failed to retrieve from keychain (status: \(status))"
            case .deleteFailed(let status):
                return "Failed to delete from keychain (status: \(status))"
            case .encodingFailed:
                return "Failed to encode data for keychain"
            case .decodingFailed:
                return "Failed to decode data from keychain"
            }
        }
    }
    
    private let service = "com.mycompany.myapp"
    
    // MARK: - Token Management
    
    func storeAuthToken(_ token: String, account: String = "authToken") throws {
        let data = token.data(using: .utf8)!
        try store(data, account: account)
    }
    
    func retrieveAuthToken(account: String = "authToken") -> String? {
        guard let data = retrieve(account: account) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    func deleteAuthToken(account: String = "authToken") throws {
        try delete(account: account)
    }
    
    // MARK: - Generic Storage
    
    func store(_ data: Data, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.saveFailed(status)
        }
    }
    
    func retrieve(account: String) -> Data? {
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
        
        return data
    }
    
    func delete(account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deleteFailed(status)
        }
    }
    
    // MARK: - Batch Operations
    
    func clearAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deleteFailed(status)
        }
    }
}



/// File-based cache for temporary data
final class CacheStorageService: @unchecked Sendable {
    static let shared = CacheStorageService()
    
    private let fileManager = FileManager.default
    private let cacheURL: URL
    private let maxCacheSize: Int64 = 100 * 1024 * 1024 // 100 MB
    
    init() {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        self.cacheURL = paths[0].appendingPathComponent("AppCache")
        
        try? fileManager.createDirectory(at: cacheURL, withIntermediateDirectories: true)
    }
    
    func cache<T: Codable>(_ object: T, forKey key: String) throws {
        let data = try JSONEncoder().encode(object)
        let filePath = cacheURL.appendingPathComponent(key)
        try data.write(to: filePath)
    }
    
    func retrieve<T: Codable>(forKey key: String, type: T.Type) throws -> T? {
        let filePath = cacheURL.appendingPathComponent(key)
        
        guard fileManager.fileExists(atPath: filePath.path) else {
            return nil
        }
        
        let data = try Data(contentsOf: filePath)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func remove(forKey key: String) throws {
        let filePath = cacheURL.appendingPathComponent(key)
        try fileManager.removeItem(at: filePath)
    }
    
    func clearAll() throws {
        try fileManager.removeItem(at: cacheURL)
        try fileManager.createDirectory(at: cacheURL, withIntermediateDirectories: true)
    }
    
    func cacheSize() -> Int64 {
        guard let enumerator = fileManager.enumerator(at: cacheURL, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        var totalSize: Int64 = 0
        for case let url as URL in enumerator {
            if let attributes = try? fileManager.attributesOfItem(atPath: url.path),
               let size = attributes[.size] as? Int64 {
                totalSize += size
            }
        }
        return totalSize
    }
}

/// User defaults wrapper for simple preferences
final class PreferencesService: @unchecked Sendable {
    static let shared = PreferencesService()
    
    private let defaults = UserDefaults.standard
    private let prefix = "com.mycompany.myapp."
    
    // MARK: - Public Methods
    
    func set<T: Codable>(_ value: T, forKey key: String) throws {
        let encoded = try JSONEncoder().encode(value)
        defaults.set(encoded, forKey: prefixedKey(key))
    }
    
    func get<T: Codable>(forKey key: String, type: T.Type) throws -> T? {
        guard let data = defaults.data(forKey: prefixedKey(key)) else {
            return nil
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func remove(forKey key: String) {
        defaults.removeObject(forKey: prefixedKey(key))
    }
    
    func clearAll() {
        defaults.dictionaryRepresentation().keys.forEach { key in
            if key.hasPrefix(prefix) {
                defaults.removeObject(forKey: key)
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func prefixedKey(_ key: String) -> String {
        prefix + key
    }
}
