# Quick Start Guide

Get up and running with the Professional iOS App Template in 5 minutes.

## 1. Clone the Template

```bash
cp -r ios-template MyNewApp
cd MyNewApp
```

## 2. Customize Project Settings

### Edit `project.yml`
```yaml
name: MyApp                    # Change to your app name
options:
  bundleIdPrefix: com.mycompany  # Change to your company domain
```

### Update bundle identifier
```bash
sed -i '' 's/MyApp/YourAppName/g' project.yml
```

## 3. Configure API & Services

### Edit `MyApp/Configuration/AppConfiguration.swift`
```swift
static let apiBaseURL = URL(string: "https://your-api.com")!
static let appVersion = "1.0.0"
static let minimumRequiredVersion = "1.0.0"
```

## 4. Generate Xcode Project

```bash
xcodegen generate
```

This creates `MyApp.xcodeproj` from `project.yml`.

## 5. Build & Run

### For Simulator
```bash
./build.sh simulator
```

### For Device Release
```bash
./generate_ipa.sh
```

Creates `build/MyApp.ipa` for side-loading.

---

## Project Structure Summary

```
MyApp/ (Source code)
├── Views/              # UI layer (SwiftUI)
├── ViewModels/         # Business logic (@Observable)
├── Models/             # Data structures (Codable)
├── Network/            # API communication
├── Database/           # Data persistence (Core Data)
├── Services/           # Auth, Keychain, etc.
├── Managers/           # ServiceContainer (dependency injection)
├── Configuration/      # App settings & constants
├── Protocols/          # Interfaces
├── Extensions/         # Swift utilities
├── Persistence/        # Secure storage
├── Resources/          # Localization, assets
└── Tools/              # Build scripts

project.yml            # XcodeGen configuration
build.sh               # Automated build script
README.md              # Full documentation
ARCHITECTURE.md        # Architecture guide
```

---

## Common Tasks

### Add New ViewModel
```swift
// Create MyApp/ViewModels/MyFeatureViewModel.swift
@Observable
final class MyFeatureViewModel {
    var data: [Model] = []
    var isLoading = false
    
    @MainActor
    func loadData() async {
        isLoading = true
        // Call service
        isLoading = false
    }
}
```

### Add New View
```swift
// Create MyApp/Views/MyFeatureView.swift
struct MyFeatureView: View {
    @State var viewModel = MyFeatureViewModel()
    
    var body: some View {
        VStack {
            // Your UI
        }
        .task {
            await viewModel.loadData()
        }
    }
}
```

### Add New Service
```swift
// Create protocol in Protocols/
protocol MyServiceProtocol {
    func performAction() async throws
}

// Implement in Services/
final class MyService: MyServiceProtocol {
    func performAction() async throws {
        // Implementation
    }
}

// Register in ServiceContainer
let myService: MyServiceProtocol = MyService()
```

### Make API Call
```swift
// Define endpoint in Network/
struct MyEndpoint: Endpoint {
    var path: String { "/api/endpoint" }
    // Implement required properties
}

// Call from ViewModel
let data: MyModel = try await networkService.request(MyEndpoint())
```

---

## Scripts

### `build.sh`
Universal build script with multiple modes:

```bash
./build.sh                    # Release (creates IPA)
./build.sh simulator          # Debug for Simulator
./build.sh debug              # Debug for Device
./build.sh test               # Run unit tests
./build.sh report             # Generate build report
```

### `generate_ipa.sh`
Quick IPA generation:

```bash
./generate_ipa.sh             # Generate IPA
./generate_ipa.sh MyAppName   # Specify custom app name
```

### `build_helper.py`
Python utilities for CI/CD:

```bash
python3 MyApp/Tools/build_helper.py simulator
python3 MyApp/Tools/build_helper.py device
python3 MyApp/Tools/build_helper.py test
python3 MyApp/Tools/build_helper.py report
python3 MyApp/Tools/build_helper.py all
```

---

## Deployment Options

### For Testing
- **Simulator**: `./build.sh simulator`
- **TestFlight**: Archive via Xcode + distribute

### For Personal Use
- **Sideloadly**: Side-load IPA on your device
- **AltStore**: Alternative app distribution
- **TrollStore**: Jailbreak-based installation

### For Production
- **App Store**: Archive + submit via Xcode
- **Signed Distribution**: Configure `DEVELOPMENT_TEAM` in `project.yml`

---

## Troubleshooting

### XcodeGen not found
```bash
brew install xcodegen
```

### Project generation fails
```bash
xcodegen generate --verbose
```

### Build fails with dependencies
```bash
xcodebuild clean -project MyApp.xcodeproj
rm -rf DerivedData/
```

### Simulator app won't install
```bash
xcrun simctl erase all
```

---

## Next Steps

1. ✅ Read [ARCHITECTURE.md](ARCHITECTURE.md) for detailed architecture
2. ✅ Explore [README.md](README.md) for full documentation
3. ✅ Customize configuration for your app
4. ✅ Add your first feature using the MVVM pattern
5. ✅ Implement authentication if needed
6. ✅ Set up your API endpoints
7. ✅ Configure database models
8. ✅ Build and test your app

---

## Support

For issues or questions:
1. Check the documentation
2. Review architecture examples
3. Look at existing ViewModels and Services
4. Ensure all dependencies are installed
5. Check build logs for detailed errors

---

## Version Information

- **Minimum iOS**: 16.0
- **Swift Version**: 6.0
- **Architecture**: MVVM + Services
- **State Management**: @Observable
- **Database**: Core Data + SQLite
- **Network**: Async/Await
- **Build System**: XcodeGen

Enjoy building! 🚀
