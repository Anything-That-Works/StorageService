//
//  KeychainError.swift
//  StarConnect
//
//  Created by Promal on 7/8/25.
//

import Foundation

enum KeychainError: Error {
    case duplicateItem
    case itemNotFound
    case invalidData
    case unexpectedStatus(OSStatus)
    case secureEnclaveNotAvailable
    case accessControlCreationFailed
    case keyCreationFailed(CFError?)
    public var localizedDescription: String {
        switch self {
        case .unexpectedStatus(let status):
            return "Keychain operation failed with status: \(status)"
        case .itemNotFound:
            return "Item not found in keychain"
        case .invalidData:
            return "Invalid data retrieved from keychain"
        case .secureEnclaveNotAvailable:
            return "Secure Enclave is not available on this device"
        case .accessControlCreationFailed:
            return "Failed to create access control for Secure Enclave key"
        case .keyCreationFailed(let error):
            return "Failed to create Secure Enclave key: \(error?.localizedDescription ?? "Unknown error")"
        case .duplicateItem:
            return "Duplicate item found in keychain"
        }
    }
}
