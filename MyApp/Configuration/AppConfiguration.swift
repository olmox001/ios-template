import Foundation

/// Application configuration and constants
struct AppConfiguration {
    // API Configuration
    static let apiBaseURL = URL(string: "https://api.example.com")!
    static let apiTimeout: TimeInterval = 30.0
    
    // Database
    static let databaseName = "MyApp"
    static let enableCloudSync = false
    
    // Feature Flags
    static let betaFeaturesEnabled = false
    static let analyticsEnabled = true
    static let crashReportingEnabled = true
    
    // UI
    static let animationDuration: TimeInterval = 0.3
    static let debugModeEnabled = false
    
    // Versioning
    static let appVersion = "1.0.0"
    static let minimumRequiredVersion = "1.0.0"
}

/// App constants
struct AppConstants {
    // Dimensions
    static let cornerRadius: CGFloat = 8.0
    static let padding: CGFloat = 16.0
    static let spacing: CGFloat = 12.0
    
    // Timeouts
    static let networkTimeout: TimeInterval = 30.0
    static let syncInterval: TimeInterval = 60.0
    
    // Limits
    static let maxRetries = 3
    static let maxCacheSize = 100 * 1024 * 1024 // 100 MB
    
    // Strings
    struct Strings {
        static let appName = "MyApp"
        static let errorOccurred = "An error occurred"
        static let tryAgain = "Try Again"
        static let cancel = "Cancel"
        static let ok = "OK"
    }
}
