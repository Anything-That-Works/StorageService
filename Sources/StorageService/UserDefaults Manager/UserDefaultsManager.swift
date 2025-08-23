//
//  UserDefaultsManager.swift
//  StarConnect
//
//  Created by Starconnect on 7/19/25.
//

import Foundation

/// A `StorageService` implementation that uses `UserDefaults`
/// for lightweight, key-value storage of `Codable` items.
///
/// Best suited for non-sensitive data like user preferences,
/// app settings, or cached values.
///
/// Example:
/// ```swift
/// struct Settings: Codable { var darkMode: Bool }
/// let storage = UserDefaultsManager()
/// try await storage.save(Settings(darkMode: true), forKey: "settings")
/// let settings = try await storage.load(Settings.self, forKey: "settings")
/// ```
public final class UserDefaultsManager: StorageService {
    public init() {}
    
    // MARK: - Codable Objects
    public func save<T: Codable>(_ item: T, forKey key: String) async throws {
        let data = try JSONEncoder().encode(item)
        UserDefaults.standard.set(data, forKey: key)
#if DEBUG
        print("✅ Successfully saved Codable item for key '\(key)': \(item)")
#endif
    }
    
    public func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            throw UserDefaultsError.itemNotFound
        }
        let decoded = try JSONDecoder().decode(type, from: data)
#if DEBUG
        print("✅ Successfully loaded Codable item for key '\(key)': \(decoded)")
#endif
        return decoded
    }
    
    // MARK: - Primitive Types
    public func save<T>(_ value: T, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
#if DEBUG
        print("✅ Saved primitive value in UserDefaults for key '\(key)': \(value)")
#endif
    }
    
    public func load<T>(_ type: T.Type, forKey key: String) throws -> T {
        guard let value = UserDefaults.standard.object(forKey: key) as? T else {
            throw UserDefaultsError.itemNotFound
        }
#if DEBUG
        print("✅ Retrieved primitive value for key '\(key)': \(value)")
#endif
        return value
    }
    
    
    // MARK: - Common Operations
    public func delete(forKey key: String) {
        UserDefaults.standard.removeObject(forKey: key)
#if DEBUG
        print("🗑️ Deleted value for key '\(key)'")
#endif
    }
    
    public func exists(forKey key: String) -> Bool {
        let exists = UserDefaults.standard.object(forKey: key) != nil
#if DEBUG
        print(exists
              ? "✅ Value exists for key '\(key)'"
              : "⚠️ Value does not exist for key '\(key)'")
#endif
        return exists
    }
    
    public func deleteAll() throws {
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
#if DEBUG
        print("🗑️ Deleted all UserDefaults values")
#endif
    }
}
