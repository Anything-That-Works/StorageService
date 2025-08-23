//
//  Person.swift
//  Sample
//
//  Created by Promal on 23/8/25.
//

import Foundation

struct Person: Codable, Identifiable {
    var id: String
    var name: String
    var occupation: String?

    init(_ name: String, occupation: String? = nil) {
        self.id = UUID().uuidString
        self.name = name
        self.occupation = occupation
    }
}
