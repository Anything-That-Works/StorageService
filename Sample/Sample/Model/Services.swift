//
//  Services.swift
//  Sample
//
//  Created by Promal on 23/8/25.
//

import Foundation

enum Services: CaseIterable {
    case keychain
    case keychainWithSecureEnclave
    case userDefaults
    case fileStorage

    var displayName: String {
        switch self {
        case .keychain:
            return "Keychain"
        case .userDefaults:
            return "UserDefaults"
        case .fileStorage:
            return "FileManager"
        case .keychainWithSecureEnclave:
            return "Keychain (Secure Enclave)"
        }
    }
}
