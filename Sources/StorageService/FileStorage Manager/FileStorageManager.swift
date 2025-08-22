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
        } catch {
            throw StorageError.saveFailed(underlying: error)
        }
    }

    public func load<T: Codable>(_ type: T.Type, forKey key: String) async throws -> T {
        let url = storageDirectory.appendingPathComponent("\(key).json")

        guard FileManager.default.fileExists(atPath: url.path) else {
            throw StorageError.itemNotFound(key: key)
        }

        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode(type, from: data)
        } catch {
            throw StorageError.loadFailed(underlying: error)
        }
    }

    public func delete(forKey key: String) async throws {
        let url = storageDirectory.appendingPathComponent("\(key).json")

        guard FileManager.default.fileExists(atPath: url.path) else {
            throw StorageError.itemNotFound(key: key)
        }

        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            throw StorageError.deleteFailed(underlying: error)
        }
    }

    public func exists(forKey key: String) async -> Bool {
        let url = storageDirectory.appendingPathComponent("\(key).json")
        return FileManager.default.fileExists(atPath: url.path)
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
            } catch {
                throw StorageError.deleteAllFailed(underlying: error)
            }
        }
    }
}
