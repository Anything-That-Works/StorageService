//
//  ViewModel.swift
//  Sample
//
//  Created by Promal on 23/8/25.
//

import Foundation
import StorageService

@MainActor
class ViewModel: ObservableObject {
    @Published var person: Person?
    @Published var existsInStorage = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    let storage: StorageService
    @Published var storageKey: String = "MyKey"

    init(_ storage: StorageService) {
        self.storage = storage
    }

    init() {
        self.storage = KeychainManager()
    }

    func save() {
        guard let person = person else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await storage.save(person, forKey: storageKey)
                existsInStorage = true
            } catch {
                errorMessage = "Failed to save: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }

    func load() {
        isLoading = true
        errorMessage = nil
        person = nil

        Task {
            do {
                let loadedPerson = try await storage.load(Person.self, forKey: storageKey)
                person = loadedPerson
                existsInStorage = true
            } catch {
                errorMessage = "Failed to load: \(error.localizedDescription)"
                existsInStorage = false
            }
            isLoading = false
        }
    }

    func checkIfExists() {
        Task {
            let exists = await storage.exists(forKey: storageKey)
            existsInStorage = exists
        }
    }

    func delete() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await storage.delete(forKey: storageKey)
                person = nil
                existsInStorage = false
            } catch {
                errorMessage = "Failed to delete: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }

    func deleteAll() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await storage.deleteAll()
                person = nil
                existsInStorage = false
            } catch {
                errorMessage = "Failed to delete all: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }
}
