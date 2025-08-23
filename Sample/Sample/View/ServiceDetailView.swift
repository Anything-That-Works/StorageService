//
//  ServiceDetailView.swift
//  Sample
//
//  Created by Promal on 23/8/25.
//

import StorageService
import SwiftUI

struct ServiceDetailView: View {
    let service: Services
    @StateObject private var viewModel: ViewModel

    init(_ service: Services) {
        self.service = service

        let storageService: StorageService
        switch service {
        case .keychain:
            storageService = KeychainManager()
        case .userDefaults:
            storageService = UserDefaultsManager()
        case .fileStorage:
            storageService = FileStorageManager(for: .cachesDirectory)
        case .keychainWithSecureEnclave:
            storageService = KeychainManager(useSecureEnclave: true)
        }
        self._viewModel = StateObject(wrappedValue: ViewModel(storageService))
    }

    @State private var name = ""
    @State private var occupation = ""

    var body: some View {
        VStack {
            Text("Testing storage for \(service.displayName)")
                .font(.subheadline)
            Form {
                Section("Storage Key") {
                    TextField(
                        "Enter your storage key",
                        text: $viewModel.storageKey
                    )
                }
                Section("Adding State data") {
                    TextField("Enter your name", text: $name)
                    TextField("Enter your occupation", text: $occupation)
                    Button("Save") {
                        viewModel.person = Person(name, occupation: occupation)
                        viewModel.save()
                    }
                    .frame(maxWidth: .infinity)
                }
                Button("Clear All State") {
                    name = ""
                    occupation = ""
                    viewModel.person = nil
                }
                .frame(maxWidth: .infinity)
                Section("loading from Storage") {
                    Text(viewModel.person?.name ?? "No data found")
                    Text(viewModel.person?.occupation ?? "No data found")
                    Button("Load") {
                        viewModel.load()
                    }
                    .frame(maxWidth: .infinity)
                }
                Section("Check Existance") {
                    Text(
                        viewModel.existsInStorage
                        ? "Data was saved" : "Data was not saved"
                    )
                    Button("Check", action: viewModel.checkIfExists)

                        .frame(maxWidth: .infinity)
                }

                Section("Delete from Storage") {
                    Button("Delete", action: viewModel.delete)
                        .frame(maxWidth: .infinity)
                    Button("Delete All", action: viewModel.deleteAll)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(service.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ServiceDetailView(.keychainWithSecureEnclave)
}
