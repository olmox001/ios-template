import Foundation

/// Base protocol for all data models
protocol Identifiable: Codable {
    associatedtype ID: Hashable & Codable
    var id: ID { get }
}

/// User model for authentication and user data
struct User: Codable, Hashable {
    let id: String
    let email: String
    let username: String
    var profile: UserProfile
    var preferences: UserPreferences
    let createdAt: Date
    var updatedAt: Date
    
    struct UserProfile: Codable, Hashable {
        var firstName: String
        var lastName: String
        var avatar: URL?
        var bio: String?
    }
    
    struct UserPreferences: Codable, Hashable {
        var theme: AppTheme = .system
        var notifications: NotificationSettings = NotificationSettings()
        var language: String = "en"
    }
}

/// Application theme setting
enum AppTheme: String, Codable {
    case light
    case dark
    case system
}

/// Notification settings
struct NotificationSettings: Codable, Hashable {
    var pushNotifications: Bool = true
    var emailNotifications: Bool = true
    var soundEnabled: Bool = true
    var vibrationEnabled: Bool = true
}

/// Generic response wrapper for API responses
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let error: String?
    let timestamp: Date
}

/// Pagination model
struct PaginationMetadata: Codable, Hashable {
    let currentPage: Int
    let pageSize: Int
    let totalItems: Int
    let totalPages: Int
    
    var hasNextPage: Bool { currentPage < totalPages }
    var hasPreviousPage: Bool { currentPage > 1 }
}

/// Generic paginated response
struct PaginatedResponse<T: Codable>: Codable {
    let items: [T]
    let pagination: PaginationMetadata
}
