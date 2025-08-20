//
//  UserDefaultsError.swift
//  StarConnect
//
//  Created by Promal on 7/8/25.
//

import Foundation

enum UserDefaultsError: Error {
    case encodingFailed
    case decodingFailed
    case itemNotFound
}
