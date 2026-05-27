# Architecture Guide

## Project Structure Overview

This template provides a **production-ready iOS app architecture** designed for scalability and maintainability.

## Directory Structure

```
MyApp/
│
├── Views/                      # SwiftUI presentation layer
│   ├── ContentView.swift       # App entry point & navigation
│   ├── MainView.swift          # Primary UI
│   ├── HomeView.swift          # Home screen
│   ├── LoginView.swift         # Authentication UI
│   ├── UserListView.swift      # Data display example
│   └── SettingsView.swift      # Settings UI
│
├── ViewModels/                 # Business logic & state (MVVM)
│   ├── ListViewModels.swift    # UserListVM, SettingsVM
│   └── [AuthViewModel.swift]   # Add as needed
│
├── Models/                     # Data structures & DTOs
│   ├── CoreModels.swift        # User, APIResponse, Pagination
│   └── [DomainModels.swift]    # Add domain-specific models
│
├── Network/                    # API communication layer
│   ├── NetworkService.swift    # RESTful client
│   └── [Endpoints/]            # API endpoint definitions
│
├── Database/                   # Data persistence
│   └── DatabaseService.swift   # Core Data + SQLite wrapper
│
├── Services/                   # Business logic services
│   └── AuthenticationService.swift # Auth + Keychain
│
├── Managers/                   # Service orchestration
│   └── ServiceContainer.swift  # Dependency injection
│
├── Configuration/              # App settings & constants
│   └── AppConfiguration.swift  # Global config
│
├── Protocols/                  # Interfaces & contracts
│   └── CommonProtocols.swift   # Protocol definitions
│
├── Extensions/                 # Swift language extensions
│   └── CommonExtensions.swift  # String, Date, Array utils
│
├── Persistence/                # Secure storage
│   └── README.md               # Keychain & encryption
│
├── Resources/                  # App assets
│   ├── Localization/           # i18n strings
│   └── Data/                   # JSON, plist files
│
├── Assets.xcassets/            # Images, colors, icons
│   └── AppIcon.appiconset/     # App icons
│
└── Tools/                      # Build & utility scripts
    ├── build_helper.py         # Python build utilities
    └── README.md               # Tool documentation

Root Level:
├── project.yml                 # XcodeGen configuration
├── generate_ipa.sh             # IPA generation script
├── build.sh                    # Comprehensive build automation
└── README.md                   # Main documentation
```

## Architecture Layers

### 1. Presentation Layer (Views)
```
SwiftUI Views
    ↓
    ├─ Observe ViewModels
    ├─ Dispatch Actions
    └─ Reflect State Changes
```

**Responsibilities:**
- Render UI
- Handle user interaction
- Observe ViewModel state
- Never perform network or database operations directly

**Files:** `Views/*.swift`

### 2. View Model Layer (ViewModels)
```
@Observable ViewModels
    ↓
    ├─ Manage state (@State properties)
    ├─ Execute business logic
    └─ Delegate to Services
```

**Responsibilities:**
- Manage view state
- Execute actions from Views
- Coordinate service calls
- Error handling & state updates

**Files:** `ViewModels/*.swift`

### 3. Service Layer
```
Services (Network, Database, Auth)
    ↓
    ├─ NetworkService
    ├─ DatabaseService
    ├─ AuthenticationService
    ├─ LoggerService
    └─ AnalyticsService
```

**Responsibilities:**
- Handle API calls
- Manage database operations
- Authentication & authorization
- Logging and analytics
- Cache management

**Files:** `Network/`, `Database/`, `Services/`, `Managers/`

### 4. Data Layer (Models & Protocols)
```
Data Models
    ├─ User, APIResponse, Pagination
    ├─ Core Data entities
    └─ DTOs (Data Transfer Objects)
```

**Responsibilities:**
- Define data structures
- Implement Codable for JSON serialization
- Specify protocols and contracts

**Files:** `Models/`, `Protocols/`

## Key Services

### NetworkService
Generic REST client with automatic error handling and pagination.

```swift
// Define endpoint
struct UserListEndpoint: Endpoint {
    var baseURL: URL { AppConfiguration.apiBaseURL }
    var path: String { "/api/users" }
    var method: HTTPMethod { .get }
}

// Call endpoint
let users: [User] = try await networkService.request(UserListEndpoint())
```

### DatabaseService
Core Data wrapper with CRUD operations and query support.

```swift
// Fetch with predicate
let predicate = NSPredicate(format: "email == %@", email)
let users = try databaseService.fetch(User.self, predicate: predicate)

// Save entity
try databaseService.save(entity: user)

// Delete entity
try databaseService.delete(entity: user)
```

### AuthenticationService
Secure token management with Keychain storage.

```swift
// Login
try await authService.login(email: "user@example.com", password: "password")

// Logout
try authService.logout()

// Check authentication
if authService.isAuthenticated {
    // User is logged in
}
```

### ServiceContainer
Central registry for all services.

```swift
let services = ServiceContainer.shared
services.networkService.request(endpoint)
services.databaseService.fetch(User.self)
services.authService.currentUser
services.loggerService.log("Message", level: .info)
services.analyticsService.trackEvent("event_name")
```

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────┐
│               SwiftUI Views                              │
│  (HomeView, UserListView, SettingsView, etc.)           │
└────────────────┬────────────────────────────────────────┘
                 │ observes & updates
                 ↓
┌─────────────────────────────────────────────────────────┐
│           @Observable ViewModels                         │
│  (UserListViewModel, SettingsViewModel, etc.)           │
└────────────────┬────────────────────────────────────────┘
                 │ calls
                 ↓
┌─────────────────────────────────────────────────────────┐
│            ServiceContainer                              │
│  ├─ NetworkService (REST API)                           │
│  ├─ DatabaseService (Core Data)                         │
│  ├─ AuthenticationService (Keychain)                    │
│  ├─ PersistenceService (File Storage)                   │
│  ├─ LoggerService                                       │
│  └─ AnalyticsService                                    │
└────────────────┬────────────────────────────────────────┘
                 │ operates on
                 ↓
┌─────────────────────────────────────────────────────────┐
│             Data Models                                  │
│  ├─ Core Data (SQLite)                                  │
│  ├─ Network Cache                                       │
│  ├─ Keychain (Secure Storage)                           │
│  └─ File System                                         │
└─────────────────────────────────────────────────────────┘
```

## Design Patterns Used

### 1. MVVM (Model-View-ViewModel)
- **View**: UI components (SwiftUI)
- **ViewModel**: Business logic and state (@Observable)
- **Model**: Data structures (Codable)

### 2. Service Locator (ServiceContainer)
- Centralized access to all services
- Single source of truth
- Easy testing with mock services

### 3. Repository Pattern
- DatabaseService abstracts data access
- NetworkService abstracts API access
- ViewModels use repositories through ServiceContainer

### 4. Dependency Injection
- Services injected into ViewModels
- Constructor injection
- Reduces coupling

### 5. Observable Pattern (@Observable)
- SwiftUI state management
- Automatic view updates on state changes
- Reactive programming model

## Adding New Features

### Add New ViewModel
1. Create `YourFeatureViewModel.swift` in `ViewModels/`
2. Mark class with `@Observable`
3. Define state properties
4. Implement action methods calling services

```swift
@Observable
final class YourFeatureViewModel {
    var data: [YourModel] = []
    var isLoading = false
    var errorMessage: String?
    
    private let networkService: NetworkService
    
    init(networkService: NetworkService = .shared) {
        self.networkService = networkService
    }
    
    @MainActor
    func loadData() async {
        isLoading = true
        do {
            data = try await networkService.request(YourEndpoint())
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
```

### Add New Service
1. Define protocol in `Protocols/`
2. Implement in `Services/` or `Managers/`
3. Register in `ServiceContainer`

```swift
protocol YourServiceProtocol {
    func performAction() async throws
}

final class YourService: YourServiceProtocol {
    func performAction() async throws {
        // Implementation
    }
}

// In ServiceContainer
let yourService: YourServiceProtocol = YourService()
```

### Add New Model
1. Create in `Models/`
2. Conform to `Codable`
3. Use in ViewModels and Services

```swift
struct YourModel: Codable {
    let id: String
    let name: String
    let createdAt: Date
}
```

## Best Practices

### ✅ Do's
- Use `@MainActor` for UI updates in async functions
- Inject dependencies through constructors
- Handle all errors in ViewModels
- Use ServiceContainer for all services
- Log important events
- Validate user input in ViewModels
- Cache frequently accessed data

### ❌ Don'ts
- Don't make network calls directly in Views
- Don't instantiate services independently
- Don't block the main thread
- Don't hardcode values (use Configuration)
- Don't ignore errors
- Don't directly access UserDefaults (use PersistenceService)
- Don't skip type safety

## Testing

### Unit Tests
- Test ViewModels with mock services
- Test Models (serialization/deserialization)
- Test Extensions

### Integration Tests
- Test service layer with mock API
- Test database operations
- Test authentication flow

### Example Mock Service
```swift
class MockNetworkService: NetworkServiceProtocol {
    func request<T: Codable>(_ endpoint: Endpoint) async throws -> T {
        // Return test data
    }
}

// In tests
let mockService = MockNetworkService()
let viewModel = UserListViewModel(networkService: mockService)
```

## Configuration & Constants

Edit `AppConfiguration.swift` for:
- API base URL and timeouts
- Database names
- Feature flags
- App version
- Feature toggles

```swift
struct AppConfiguration {
    static let apiBaseURL = URL(string: "https://api.example.com")!
    static let apiTimeout: TimeInterval = 30.0
    static let betaFeaturesEnabled = false
    static let analyticsEnabled = true
}
```

## Security Considerations

1. **Sensitive Data**: Always store in Keychain via `KeychainService`
2. **API Keys**: Never hardcode, use environment or configuration
3. **HTTPS Only**: Use secure endpoints
4. **Token Refresh**: Implement in AuthenticationService
5. **Data Validation**: Validate all user input
6. **Error Messages**: Don't expose sensitive info

## Performance Optimization

1. **Lazy Loading**: Load data on demand
2. **Pagination**: Use PaginatedResponse for large datasets
3. **Caching**: Cache API responses
4. **Background Processing**: Use async/await for network
5. **Memory Management**: Use weak references where needed
6. **Efficient Database Queries**: Use predicates

## Documentation

- Add comments for complex logic
- Document public APIs
- Keep README updated
- Maintain architecture diagrams
- Document design decisions
