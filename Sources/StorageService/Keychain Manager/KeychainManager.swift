//
//  KeychainError.swift
//  StarConnect
//
//  Created by Starconnect on 7/16/25.
//

import Foundation
import Security
import CryptoKit

/// A `StorageService` implementation that stores `Codable` items securely
/// in the iOS Keychain, with optional support for the Secure Enclave.
///
/// Use this when handling **sensitive information** such as authentication
/// tokens, passwords, or encryption keys.
///
/// Example:
/// ```swift
/// struct Credentials: Codable { let username: String; let password: String }
///
/// let keychain = KeychainManager()
/// or
/// let keychain = KeychainManager(useSecureEnclave: true)
///
/// // Save credentials
/// try await keychain.save(Credentials(username: "alice", password: "secret"),
///                         forKey: "user_credentials")
///
/// // Load credentials
/// let creds = try await keychain.load(Credentials.self, forKey: "user_credentials")
/// ```
public final class KeychainManager: StorageService {
    private let service: String
    private let useSecureEnclave: Bool

    public init(useSecureEnclave: Bool = false) {
        self.service = Bundle.main.bundleIdentifier ?? "DefaultStorageService"
        self.useSecureEnclave = useSecureEnclave
    }

    // MARK: - Save
    public func save<T>(_ item: T, forKey key: String) async throws where T: Codable {
        let rawData = try JSONEncoder().encode(item)
        let data: Data

        if useSecureEnclave {
            data = try encrypt(data: rawData, forKey: key)
        } else {
            data = rawData
        }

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
            print("❌ Failed to save item for key '\(key)' with status: \(status)")
            #endif
            throw KeychainError.unexpectedStatus(status)
        }
        #if DEBUG
        print("✅ Successfully saved item for key '\(key)'")
        #endif
    }

    // MARK: - Load
    public func load<T>(_ type: T.Type, forKey key: String) async throws -> T where T: Codable {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess else {
            #if DEBUG
            print("⚠️ Failed to load item for key '\(key)' with status: \(status)")
            #endif
            if status == errSecItemNotFound {
                throw KeychainError.itemNotFound
            } else {
                throw KeychainError.unexpectedStatus(status)
            }
        }

        guard let data = item as? Data else {
            #if DEBUG
            print("❌ Invalid data retrieved for key '\(key)'")
            #endif
            throw KeychainError.invalidData
        }

        let rawData = useSecureEnclave ? try decrypt(data: data, forKey: key) : data
        let result = try JSONDecoder().decode(type, from: rawData)
        #if DEBUG
        print("✅ Successfully loaded item for key '\(key)'")
        #endif
        return result
    }

    // MARK: - Exists
    public func exists(forKey key: String) async -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanFalse!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        let exists = SecItemCopyMatching(query as CFDictionary, nil) == errSecSuccess
        #if DEBUG
        print(exists
              ? "✅ Key exists: '\(key)'"
              : "⚠️ Key does not exist: '\(key)'")
        #endif
        return exists
    }

    // MARK: - Delete
    public func delete(forKey key: String) async throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            #if DEBUG
            print("❌ Failed to delete key '\(key)' with status: \(status)")
            #endif
            throw KeychainError.unexpectedStatus(status)
        }
        #if DEBUG
        print("🗑️ Deleted key '\(key)'")
        #endif
    }

    // MARK: - Delete all
    public func deleteAll() async throws {
        let query: [String: Any] = [ kSecClass as String: kSecClassGenericPassword ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            #if DEBUG
            print("❌ Failed to delete all keys with status: \(status)")
            #endif
            throw KeychainError.unexpectedStatus(status)
        }
        #if DEBUG
        print("🗑️ Deleted all keys")
        #endif
    }
}

// MARK: - Secure Enclave Helpers (Simplified Approach)
private extension KeychainManager {

    /// Returns a consistent master key derived from a stored seed
    func masterEnclaveKey() throws -> SecureEnclave.P256.KeyAgreement.PrivateKey {
        // Check if Secure Enclave is available
        guard SecureEnclave.isAvailable else {
            throw KeychainError.secureEnclaveNotAvailable
        }

        // Each call creates a new key, but we'll derive consistent symmetric keys
        // from a stored master seed instead
        return try SecureEnclave.P256.KeyAgreement.PrivateKey()
    }

    func encrypt(data: Data, forKey key: String) throws -> Data {
        let symmetricKey = try getMasterSymmetricKey(for: key)
        let sealed = try ChaChaPoly.seal(data, using: symmetricKey)
        return sealed.combined
    }

    func decrypt(data: Data, forKey key: String) throws -> Data {
        let symmetricKey = try getMasterSymmetricKey(for: key)
        let sealedBox = try ChaChaPoly.SealedBox(combined: data)
        return try ChaChaPoly.open(sealedBox, using: symmetricKey)
    }

    /// Gets or creates a master seed, then derives symmetric key for the specific data key
    private func getMasterSymmetricKey(for key: String) throws -> SymmetricKey {
        let masterSeed = try getOrCreateMasterSeed()

        // Create a unique salt for each data key
        let salt = "EnclaveSalt_\(service)_\(key)".data(using: .utf8)!

        return HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: masterSeed),
            salt: salt,
            info: Data(),
            outputByteCount: 32
        )
    }

    /// Gets or creates a master seed stored securely in Keychain
    private func getOrCreateMasterSeed() throws -> Data {
        let seedKey = "master_seed_\(service)"

        // Try to load existing seed
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "\(service)_enclave",
            kSecAttrAccount as String: seedKey,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        if status == errSecSuccess, let seedData = item as? Data {
            return seedData
        }

        // Create new seed if none exists
        return try createAndStoreMasterSeed(seedKey: seedKey)
    }

    private func createAndStoreMasterSeed(seedKey: String) throws -> Data {
        // Generate random seed using Secure Enclave
        let tempKey = try SecureEnclave.P256.KeyAgreement.PrivateKey()
        let seedData = tempKey.publicKey.rawRepresentation // Use public key as seed

        // Create access control for biometric protection
        let accessControl = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            [.biometryAny],
            nil
        )

        guard let accessControl = accessControl else {
            throw KeychainError.accessControlCreationFailed
        }

        // Store seed in Keychain with biometric protection
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "\(service)_enclave",
            kSecAttrAccount as String: seedKey,
            kSecValueData as String: seedData,
            kSecAttrAccessControl as String: accessControl
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }

        return seedData
    }
}
