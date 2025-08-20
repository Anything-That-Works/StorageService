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
}
