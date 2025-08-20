//
//  KeychainError.swift
//  StarConnect
//
//  Created by Starconnect on 7/16/25.
//

import Foundation
import Security

public final class KeychainManager: StorageService {
    public static let shared = KeychainManager()

    private init() {}

    public func save<T>(_ item: T, forKey key: String) async throws where T: Decodable & Encodable {
        let service: String = Bundle.main.bundleIdentifier ?? "DefaultService"

        do {
            let data = try JSONEncoder().encode(item)
            try await delete(forKey: key)

            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key,
                kSecValueData as String: data
            ]

            let status = SecItemAdd(query as CFDictionary, nil)
            guard status == errSecSuccess else {
                #if DEBUG
                print("❌ Failed to save Codable item to Keychain for key '\(key)': OSStatus \(status)")
                #endif
                throw KeychainError.unexpectedStatus(status)
            }
            #if DEBUG
            print("✅ Successfully saved Codable item to Keychain for key '\(key)': \(item)")
            #endif
        } catch {
            #if DEBUG
            print("❌ Failed to encode item for Keychain key '\(key)':", error)
            #endif
            throw error
        }
    }

    public func load<T>(_ type: T.Type, forKey key: String) async throws -> T where T: Decodable & Encodable {
        let service: String = Bundle.main.bundleIdentifier ?? "DefaultService"

        // Create keychain query
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        // Search for item in keychain
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                #if DEBUG
                print("⚠️ No data found in Keychain for key '\(key)'")
                #endif
                throw KeychainError.itemNotFound
            } else {
                #if DEBUG
                print("❌ Failed to retrieve item from Keychain for key '\(key)': OSStatus \(status)")
                #endif
                throw KeychainError.unexpectedStatus(status)
            }
        }

        guard let data = item as? Data else {
            #if DEBUG
            print("❌ Invalid data retrieved from Keychain for key '\(key)'")
            #endif
            throw KeychainError.invalidData
        }

        do {
            let result = try JSONDecoder().decode(type, from: data)
            #if DEBUG
            print("✅ Successfully loaded Codable item from Keychain for key '\(key)': \(result)")
            #endif
            return result
        } catch {
            #if DEBUG
            print("❌ Failed to decode item from Keychain for key '\(key)':", error)
            #endif
            throw KeychainError.invalidData
        }
    }

    public func delete(forKey key: String) async throws {
        let service: String = Bundle.main.bundleIdentifier ?? "DefaultService"

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)

        if status == errSecSuccess || status == errSecItemNotFound {
            #if DEBUG
            print("🗑️ Deleted value from Keychain for key '\(key)'")
            #endif
        } else {
            #if DEBUG
            print("❌ Failed to delete item from Keychain for key '\(key)': OSStatus \(status)")
            #endif
            throw KeychainError.unexpectedStatus(status)
        }
    }

    public func exists(forKey key: String) async -> Bool {
        let service: String = Bundle.main.bundleIdentifier ?? "DefaultService"

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanFalse!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        let status = SecItemCopyMatching(query as CFDictionary, nil)
        let exists = status == errSecSuccess
        #if DEBUG
        print(exists
              ? "✅ Value exists in Keychain for key '\(key)'"
              : "⚠️ Value does not exist in Keychain for key '\(key)'")
        #endif
        return exists
    }

    public func deleteAll() async throws {
        let query: [String: Any] = [ kSecClass as String: kSecClassGenericPassword ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
        #if DEBUG
        print("🗑️ Deleted all Keychain values")
        #endif
    }
}
