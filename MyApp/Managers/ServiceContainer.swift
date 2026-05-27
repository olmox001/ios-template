import Foundation

/// Core Service Container - manages all application services
@MainActor
final class ServiceContainer {
    static let shared = ServiceContainer()
    
    // Services
    let networkService: NetworkService
    let databaseService: DatabaseService
    let authService: AuthenticationService
    let persistenceService: PersistenceService
    let loggerService: LoggerService
    let analyticsService: AnalyticsService
    
    private init() {
        self.networkService = NetworkService.shared
        self.databaseService = DatabaseService.shared
        self.authService = AuthenticationService.shared
        self.persistenceService = PersistenceService.shared
        self.loggerService = LoggerService.shared
        self.analyticsService = AnalyticsService.shared
        
        setupServices()
    }
    
    private func setupServices() {
        loggerService.log("ServiceContainer initialized", level: .info)
    }
}

/// Logging service
final class LoggerService: Sendable {
    static let shared = LoggerService()
    
    enum LogLevel: String {
        case debug = "DEBUG"
        case info = "INFO"
        case warning = "WARNING"
        case error = "ERROR"
    }
    
    private init() {}
    
    func log(_ message: String, level: LogLevel = .info, file: String = #file, function: String = #function, line: Int = #line) {
        let filename = URL(fileURLWithPath: file).lastPathComponent
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let logMessage = "[\(timestamp)] [\(level.rawValue)] \(filename):\(line) \(function) - \(message)"
        
        #if DEBUG
        print(logMessage)
        #endif
        
        if AppConfiguration.debugModeEnabled {
            // Save to file for debugging
            saveLogToFile(logMessage)
        }
    }
    
    private func saveLogToFile(_ message: String) {
        // Implementation for file-based logging
    }
}

/// Analytics service
final class AnalyticsService: Sendable {
    static let shared = AnalyticsService()
    
    private init() {}
    
    func trackEvent(_ name: String, parameters: [String: Any]? = nil) {
        guard AppConfiguration.analyticsEnabled else { return }
        // Implementation for analytics tracking
    }
    
    func trackScreenView(_ screenName: String) {
        guard AppConfiguration.analyticsEnabled else { return }
        trackEvent("screen_view", parameters: ["screen_name": screenName])
    }
    
    func trackError(_ error: Error) {
        guard AppConfiguration.crashReportingEnabled else { return }
        trackEvent("error_occurred", parameters: ["error": error.localizedDescription])
    }
}
