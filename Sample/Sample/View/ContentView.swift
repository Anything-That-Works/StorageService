//
//  ContentView.swift
//  Sample
//
//  Created by Promal on 22/8/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                ForEach(Services.allCases, id: \.self) { service in
                    NavigationLink(destination: ServiceDetailView(service)) {
                        Text(service.displayName)
                    }
                }
            }
            .navigationTitle("Services")
        }
    }
}

#Preview {
    ContentView()
}
