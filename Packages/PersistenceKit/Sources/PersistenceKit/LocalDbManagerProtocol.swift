//
//  LocalDbManagerProtocol.swift
//  PersistenceKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol LocalDbManager {
    func saveObjects<T>(_ obj: [T])
    func getAllObjects<T>(_ type: T.Type, where query: String?) -> [T]
    func createEntity<T>(_: T.Type) -> T
}
