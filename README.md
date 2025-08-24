# StorageService

A Swift package for easy and consistent data storage in iOS applications.

`StorageService` provides a protocol-oriented approach to data persistence, offering multiple storage mechanisms that can be used interchangeably. Whether you need to store data in `UserDefaults`, the file system, or the secure `Keychain`, this package provides a unified and simple API.

## Features

- **Protocol-Oriented Design**: Conforms to a `StorageService` protocol for a consistent API.
- **Multiple Storage Options**:
    - `UserDefaultsManager`: For storing simple, non-sensitive data.
    - `FileStorageManager`: For storing `Codable` objects as JSON files.
    - `KeychainManager`: For securely storing sensitive data like credentials or tokens.
- **Asynchronous API**: Modern `async/await` syntax for non-blocking operations.
- **Type-Safe**: Leverages Swift’s type system to ensure data integrity.
- **Easy Error Handling**: Custom error types for each storage mechanism.
- **Sample App**: Includes a sample app to demonstrate the usage of the `StorageService` package.

## Requirements

- iOS 15.0+
- Swift 5.5+

## Installation

You can add `StorageService` to your Xcode project using Swift Package Manager.

1. In Xcode, open your project and navigate to **File > Add Packages...**
2. In the "Search or Enter Package URL" field, enter the repository URL: `https://github.com/promal/StorageService`
3. For the "Dependency Rule", select the version you want to use.
4. Click "Add Package" and select the `StorageService` target.

## Usage

### The `StorageService` Protocol

All managers conform to the `StorageService` protocol, which provides a consistent set of methods:

```swift
public protocol StorageService: AnyObject, Sendable {
    func save<T: Codable>(_ item: T, forKey key: String) async throws
    func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T
    func delete(forKey key: String) async throws
    func exists(forKey key: String) async -> Bool
    func deleteAll() async throws
}
```

### `UserDefaultsManager`

A manager for `UserDefaults`.

```swift
import StorageService

let userDefaultsManager = UserDefaultsManager()

// Save a Codable object
let user = User(name: "Promal", id: 123)
try await userDefaultsManager.save(user, forKey: "currentUser")

// Load a Codable object
let loadedUser: User = try await userDefaultsManager.load(User.self, forKey: "currentUser")

// Save a primitive value
userDefaultsManager.save("John Doe", forKey: "username")
let username: String = try userDefaultsManager.load(String.self, forKey: "username")
```

### `FileStorageManager`

Store `Codable` objects as JSON files in a specified directory.

```swift
import StorageService

// Initialize with the default documents directory
let fileStorageManager = try FileStorageManager()

// Or specify a custom directory
let cacheDirectory = try FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
let customManager = try FileStorageManager(directory: cacheDirectory)


// Save an item
let settings = AppSettings(isDarkMode: true)
try await fileStorageManager.save(settings, forKey: "appSettings")

// Load an item
let loadedSettings: AppSettings = try await fileStorageManager.load(AppSettings.self, forKey: "appSettings")
```

### `KeychainManager`

A manager for secure `Keychain` storage. Optionally items can be protected with Secure Enclave

```swift
import StorageService

let keychainManager = KeychainManager()

// Save a sensitive string
try await keychainManager.save("secret_token", forKey: "authToken")

// Load a sensitive string
let authToken: String = try await keychainManager.load(String.self, forKey: "authToken")
```

## Error Handling

Each storage manager has its own error type (`UserDefaultsError`, `FileStorageError`, `KeychainError`) to provide detailed information about what went wrong.

```swift
do {
    let userDefaultsManager = UserDefaultsManager()
    let user: User = try await userDefaultsManager.load(User.self, forKey: "nonExistentUser")
} catch {
    if let storageError = error as? UserDefaultsError, storageError == .itemNotFound {
        print("User not found!")
    } else {
        print("An unexpected error occurred: \(error)")
    }
}
```

## Sample App

The project includes a sample app that demonstrates how to use the `StorageService` package. To run the sample app, open the `Package.swift` file in Xcode and run the `Sample` scheme.

The sample app showcases the following:

- **Saving and loading data**: Demonstrates how to save and load data using the different storage managers.
- **Error handling**: Shows how to handle errors that may occur during storage operations.
- **SwiftUI integration**: Provides an example of how to integrate `StorageService` with a SwiftUI app.

## License

This package is licensed under the MIT License. See the `LICENSE` file for details.
