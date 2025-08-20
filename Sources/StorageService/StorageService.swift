// The Swift Programming Language
// https://docs.swift.org/swift-book


import Foundation

public protocol StorageService: AnyObject, Sendable {
    func save<T: Codable>(_ item: T, forKey key: String) async throws
    func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T
    func delete(forKey key: String) async throws
    func exists(forKey key: String) async -> Bool
    func deleteAll() async throws
}
