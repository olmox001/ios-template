import Foundation

/// Common protocols used across the app
protocol Cacheable: Codable {
    var cacheKey: String { get }
    var cacheExpiration: TimeInterval { get }
}

protocol Validatable {
    func validate() throws
}

protocol Cancellable {
    func cancel()
}

protocol Resetable {
    func reset()
}

protocol ViewController {
    func viewWillAppear()
    func viewDidAppear()
    func viewWillDisappear()
    func viewDidDisappear()
}

/// Protocol for deep linking
protocol Deeplink {
    var url: URL { get }
    var parameters: [String: String] { get }
}

/// Protocol for error handling
protocol ErrorHandler {
    func handle(_ error: Error)
}

/// Protocol for state management
protocol State: Equatable {
    associatedtype Action
    mutating func reduce(action: Action)
}
