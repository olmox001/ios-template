import Foundation

/// View Model base class
protocol ViewModelProtocol {
    associatedtype State
    var state: State { get }
    func send(_ action: Any) async
}

/// User list view model
@Observable
@MainActor
final class UserListViewModel {
    var users: [User] = []
    var isLoading = false
    var errorMessage: String?
    var currentPage = 1
    
    private let networkService: NetworkService
    
    init(networkService: NetworkService = .shared) {
        self.networkService = networkService
    }
    
    @MainActor
    func loadUsers(page: Int = 1) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Example: would call actual endpoint
            // let response: PaginatedResponse<User> = try await networkService.requestWithPagination(UserListEndpoint(page: page))
            // self.users = response.items
            // self.currentPage = page
            
            ServiceContainer.shared.analyticsService.trackScreenView("UserList")
        } catch {
            errorMessage = error.localizedDescription
            ServiceContainer.shared.loggerService.log("Failed to load users: \(error)", level: .error)
        }
        
        isLoading = false
    }
    
    func loadMore() async {
        await loadUsers(page: currentPage + 1)
    }
}

/// Settings view model
@Observable
@MainActor
final class SettingsViewModel {
    var user: User?
    var isSaving = false
    var errorMessage: String?
    
    private let authService: AuthenticationService
    private let databaseService: DatabaseService
    
    init(authService: AuthenticationService = .shared, databaseService: DatabaseService = .shared) {
        self.authService = authService
        self.databaseService = databaseService
        self.user = authService.currentUser
    }
    
    @MainActor
    func updateProfile(_ profile: User.UserProfile) async {
        isSaving = true
        errorMessage = nil
        
        do {
            // Perform update
            ServiceContainer.shared.analyticsService.trackEvent("profile_updated")
        } catch {
            errorMessage = error.localizedDescription
            ServiceContainer.shared.loggerService.log("Failed to update profile: \(error)", level: .error)
        }
        
        isSaving = false
    }
    
    @MainActor
    func updatePreferences(_ preferences: User.UserPreferences) async {
        isSaving = true
        errorMessage = nil
        
        do {
            // Perform update
            ServiceContainer.shared.analyticsService.trackEvent("preferences_updated")
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isSaving = false
    }
}
