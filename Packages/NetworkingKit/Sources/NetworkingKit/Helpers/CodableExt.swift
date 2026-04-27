//
//  CodableExt.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public extension Encodable {
    func toString() -> String? {
        let encoder = JSONEncoder()
        do {
            let jsonData = try encoder.encode(self)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            print(error.localizedDescription)
            return nil
        }
    }
}

public extension String {
    func toObject<T: Decodable>() -> T? {
        do {
            let decoder = JSONDecoder()
            guard let jsonData = data(using: .utf8) else { return nil }
            return try decoder.decode(T.self, from: jsonData)
        } catch {
            print(error)
            return nil
        }
    }

    func toDictionary() -> [String: AnyObject]? {
        guard let data = data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) as? [String: AnyObject]
    }
}
