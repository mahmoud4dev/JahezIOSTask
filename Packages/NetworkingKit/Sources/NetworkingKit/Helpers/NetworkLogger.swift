//
//  NetworkLogger.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

class NetworkLogger {
    static func log(request: URLRequest) {
        print("➡️ Request: \(request.url?.absoluteString ?? "Unknown URL")")
        print("Method: \(request.httpMethod ?? "Unknown Method")")
        if let headers = request.allHTTPHeaderFields { print("Headers: \(headers)") }
        if let body = request.httpBody {
            if let pretty = prettyPrintJSON(data: body) { print("Body (JSON):\n\(pretty)") }
            else { print("Body (Raw): \(String(decoding: body, as: UTF8.self))") }
        }
    }

    static func log(response: URLResponse?, data: Data?) {
        if let httpResponse = response as? HTTPURLResponse {
            print("⬅️ Response: \(httpResponse.url?.absoluteString ?? "Unknown URL")")
            print("Status Code: \(httpResponse.statusCode)")
        } else {
            print("⬅️ Response: Unknown response.")
        }
        if let data = data {
            if let pretty = prettyPrintJSON(data: data) { print("Response Body (JSON):\n\(pretty)") }
            else if let body = String(data: data, encoding: .utf8) { print("Response Body (Raw): \(body)") }
        }
    }

    static func log(error: Error) {
        print("❌ Error: \(error.localizedDescription)")
    }

    private static func prettyPrintJSON(data: Data) -> String? {
        guard let obj = try? JSONSerialization.jsonObject(with: data),
              let pretty = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted)
        else { return nil }
        return String(data: pretty, encoding: .utf8)
    }
}
