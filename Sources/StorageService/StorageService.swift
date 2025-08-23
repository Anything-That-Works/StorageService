// The Swift Programming Language
// https://docs.swift.org/swift-book


import Foundation

/// A protocol for storing, retrieving, and managing `Codable` data asynchronously.
/// Use this to implement storage backends like `UserDefaultsManager`, `FileStorageManager`, or `KeychainManager`
///
/// Example usage:
/// ```swift
/// struct User: Codable { let name: String }
/// let storage: StorageService = KeychainManager()
/// try await storage.save(User(name: "Alice"), forKey: "currentUser")
/// let user = try await storage.load(User.self, forKey: "currentUser")
/// let exists = await storage.exists(forKey: "currentUser")
/// try await storage.delete(forKey: "currentUser")
/// try await storage.deleteAll()
/// ```
public protocol StorageService: AnyObject, Sendable {
    func save<T: Codable>(_ item: T, forKey key: String) async throws
    func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T
    func delete(forKey key: String) async throws
    func exists(forKey key: String) async -> Bool
    func deleteAll() async throws
}
