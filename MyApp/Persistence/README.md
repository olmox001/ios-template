# Persistence

Secure storage layer for sensitive data like tokens, credentials, and encryption keys.

## Features

- Keychain integration for secure credential storage
- Encrypted local storage
- Session management
- Cache management

## Usage

### Store sensitive data in Keychain
```swift
try KeychainService.shared.store(token: authToken)
```

### Retrieve from Keychain
```swift
let token = KeychainService.shared.retrieveToken()
```

### Clear sensitive data on logout
```swift
try KeychainService.shared.deleteToken()
```
