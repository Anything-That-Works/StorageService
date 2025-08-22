//
//  FileStorageManager.swift
//  StorageService
//
//  Created by Promal on 21/8/25.
//

import Foundation

public final class FileStorageManager: StorageService {
    private let storageDirectory: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    public init(directory: URL? = nil) {
        if let directory = directory {
            
            do {
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                self.storageDirectory = directory
            } catch {
                print(error)
                self.storageDirectory = FileManager.default.temporaryDirectory
            }
            
        } else {
            self.storageDirectory = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            ).first ?? FileManager.default.temporaryDirectory
        }
    }
    
    public convenience init(for searchPath: FileManager.SearchPathDirectory) {
        let directory = FileManager.default.urls(
            for: searchPath,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        
        self.init(directory: directory)
    }
    
    public func save<T: Codable>(_ item: T, forKey key: String) async throws {
        let url = storageDirectory.appendingPathComponent("\(key).json")
        do {
            let data = try encoder.encode(item)
            try data.write(to: url, options: .atomic)
#if DEBUG
            print("💾 Saved Codable item '\(item)' to file: \(url.path)")
#endif
        } catch {
#if DEBUG
            print("❌ Failed to save Codable item for key '\(key)' at path \(url.path): \(error)")
#endif
            throw FileStorageError.saveFailed(underlying: error)
        }
    }
    
    public func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T {
        let url = storageDirectory.appendingPathComponent("\(key).json")
        guard FileManager.default.fileExists(atPath: url.path) else {
#if DEBUG
            print("⚠️ No file found for key '\(key)' at path: \(url.path)")
#endif
            throw FileStorageError.itemNotFound(key: key)
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoded = try decoder.decode(type, from: data)
#if DEBUG
            print("📂 Loaded Codable item '\(decoded)' from file: \(url.path)")
#endif
            return decoded
        } catch {
#if DEBUG
            print("❌ Failed to decode Codable item for key '\(key)' at path \(url.path): \(error)")
#endif
            throw FileStorageError.loadFailed(underlying: error)
        }
    }
    
    public func delete(forKey key: String) async throws {
        let url = storageDirectory.appendingPathComponent("\(key).json")
        guard FileManager.default.fileExists(atPath: url.path) else {
#if DEBUG
            print("⚠️ No file to delete for key '\(key)' at path: \(url.path)")
#endif
            throw FileStorageError.itemNotFound(key: key)
        }
        
        do {
            try FileManager.default.removeItem(at: url)
#if DEBUG
            print("🗑️ Deleted file for key '\(key)' at path: \(url.path)")
#endif
        } catch {
#if DEBUG
            print("❌ Failed to delete file for key '\(key)' at path \(url.path): \(error)")
#endif
            throw FileStorageError.deleteFailed(underlying: error)
        }
    }
    
    public func exists(forKey key: String) async -> Bool {
        let url = storageDirectory.appendingPathComponent("\(key).json")
        let exists = FileManager.default.fileExists(atPath: url.path)
#if DEBUG
        print(exists
              ? "✅ File exists for key '\(key)' at path: \(url.path)"
              : "⚠️ No file exists for key '\(key)' at path: \(url.path)")
#endif
        return exists
    }
    
    public func deleteAll() async throws {
        let contents = try FileManager.default.contentsOfDirectory(
            at: storageDirectory,
            includingPropertiesForKeys: nil
        )
        
        let jsonFiles = contents.filter { $0.pathExtension == "json" }
        
        for file in jsonFiles {
            do {
                try FileManager.default.removeItem(at: file)
#if DEBUG
                print("🗑️ Deleted file: \(file.path)")
#endif
            } catch {
#if DEBUG
                print("❌ Failed to delete file at path \(file.path): \(error)")
#endif
                throw FileStorageError.deleteAllFailed(underlying: error)
            }
        }
#if DEBUG
        print("🗑️ Deleted all JSON files (\(jsonFiles.count) items) in directory: \(storageDirectory.path)")
#endif
    }
}

