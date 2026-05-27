# iOS App Template

A clean, modular iOS app template with build automation. Perfect for starting new iOS projects.

## Project Structure

```
MyApp/
├── Views/           # SwiftUI views (MainView, ContentView, etc.)
├── Engine/          # Core game/app logic (GameEngine, GameTypes)
├── Rendering/       # SpriteKit scenes and rendering
├── Systems/         # Modular game systems
├── Input/           # Touch and input handling
├── Assets.xcassets/ # App icons and assets
├── Resources/       # Localization, data files
└── Tools/           # Helper scripts and utilities

project.yml         # XcodeGen configuration
generate_ipa.sh     # IPA build script
```

## Requirements

- macOS with Xcode 15+
- Swift 6.0+
- iOS 16.0+ deployment target
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) - `brew install xcodegen`

## Setup

1. **Clone/copy this template:**
```bash
cp -r ios-template MyNewApp
cd MyNewApp
```

2. **Customize the bundle ID:**
   - Edit `project.yml` and change `com.mycompany` to your bundle ID prefix
   - Update app name in `MyApp/Views/ContentView.swift`

3. **Generate Xcode project:**
```bash
xcodegen generate
```

## Building

### Using the automated build script:
```bash
chmod +x generate_ipa.sh
./generate_ipa.sh
```

This generates an unsigned IPA at `build/MyApp.ipa` that can be:
- Sideloaded via Sideloadly
- Installed via AltStore
- Installed via TrollStore

### Building for Simulator:
```bash
xcodebuild build \
  -project MyApp.xcodeproj \
  -scheme MyApp \
  -configuration Debug \
  -sdk iphonesimulator
```

### Building for Archive:
```bash
xcodebuild archive \
  -project MyApp.xcodeproj \
  -scheme MyApp \
  -configuration Release \
  -archivePath build/MyApp.xcarchive
```

## Architecture

### Views
- **MainView.swift** - Primary UI interface
- **ContentView.swift** - App entry point (@main)

### Engine
- **GameEngine.swift** - Main app/game engine with observable state
- **GameTypes.swift** - Shared types and enums

### Rendering
- **GameScene.swift** - SpriteKit scene setup (if using SpriteKit)

### Systems
Modular subsystems:
- Add physics, audio, networking, UI systems as needed
- Each system manages its own state and logic

### Input
- **TouchHandler.swift** - Centralized touch input handling

## Customization

1. **Rename the app:**
   - Update `name: MyApp` in `project.yml`
   - Update folder name from `MyApp/` to your app name
   - Update references in `generate_ipa.sh`

2. **Change deployment target:**
   - Edit `deploymentTarget` in `project.yml` (iOS 16.0 is default)

3. **Configure orientation:**
   - Modify `INFOPLIST_KEY_UISupportedInterfaceOrientations` in `project.yml`

4. **Add app icon:**
   - Replace files in `MyApp/Assets.xcassets/AppIcon.appiconset/`
   - Xcode will automatically handle the sizing

## Deployment

For unsigned IPA distribution:
- Use **Sideloadly** (recommended, most stable)
- Use **AltStore** (open source)
- Use **TrollStore** (jailbreak-based)

For signed distribution:
- Configure `DEVELOPMENT_TEAM` in `project.yml`
- Set `CODE_SIGNING_ALLOWED: YES`

## Notes

- Code signing is disabled by default for easy development
- The build script creates unsigned IPA files suitable for side-loading
- All paths are relative to the project root
- Compatible with Swift 6.0+ and async/await patterns

## License

Use this template freely for your projects.
