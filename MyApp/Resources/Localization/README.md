# Localization

Add localization strings here using `Localizable.strings` files for different languages.

Example `Localizable.strings` (English):
```
"app.title" = "MyApp";
"button.ok" = "OK";
"button.cancel" = "Cancel";
"error.network" = "Network error occurred";
```

Reference in code:
```swift
Text(String(localized: "app.title"))
```
