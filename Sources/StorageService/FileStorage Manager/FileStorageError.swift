//
//  FileStorageError.swift
//  StorageService
//
//  Created by Promal on 21/8/25.
//

import Foundation
// MARK: - Storage Errors
public enum FileStorageError: Error, LocalizedError {
    case saveFailed(underlying: Error)
    case loadFailed(underlying: Error)
    case deleteFailed(underlying: Error)
    case deleteAllFailed(underlying: Error)
    case itemNotFound(key: String)
    
    public var errorDescription: String? {
        switch self {
        case .saveFailed(let error):
            return "Failed to save item: \(error.localizedDescription)"
        case .loadFailed(let error):
            return "Failed to load item: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete item: \(error.localizedDescription)"
        case .deleteAllFailed(let error):
            return "Failed to delete all items: \(error.localizedDescription)"
        case .itemNotFound(let key):
            return "Item not found for key: \(key)"
        }
    }
}
