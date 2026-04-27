//
//  BaseEndpoint.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public typealias Parameters = [String: Any]
public typealias Headers = [String: String]

public enum RequestEncoding {
    case queryString
    case requestBody
    case multiPartFormData
}

public protocol BaseEndpoint {
    var baseUrl: URL { get }
    var requestUrl: URL { get }
    var path: String { get }
    var parameters: Parameters { get }
    var method: HTTPMethod { get }
    var headers: Headers { get }
    var encoding: RequestEncoding { get }
    var urlRequest: URLRequest { get }
}

public extension BaseEndpoint {
    var encoding: RequestEncoding {
        return .queryString
    }

    var baseUrl: URL {
        guard let url = URL(string: APISetting.baseURL) else {
            fatalError("Invalid Base URL, please check base URL.")
        }
        return url
    }

    var method: HTTPMethod {
        return .get
    }

    var parameters: Parameters {
        return [:]
    }

    var headers: Headers {
        return [:]
    }

    var requestUrl: URL {
        let strUrl = baseUrl.appendingPathComponent(path).absoluteString
        guard let url = URL(string: strUrl) else {
            fatalError("Invalid Endpoint URL, please check URL.")
        }
        return url
    }

    var urlRequest: URLRequest {
        var request = URLRequest(url: requestUrl)
        request.httpMethod = method.rawValue
        request.httpBody = httpBody
        request.url = url
        request.allHTTPHeaderFields = allHTTPHeaders
        return request
    }

    private var httpBody: Data? {
        guard encoding == .requestBody, !parameters.isEmpty else { return nil }
        return try? JSONSerialization.data(withJSONObject: parameters, options: .prettyPrinted)
    }

    private var url: URL {
        guard encoding == .queryString,
              !parameters.isEmpty,
              var urlComponents = URLComponents(url: requestUrl, resolvingAgainstBaseURL: false)
        else { return requestUrl }

        urlComponents.queryItems = parameters.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
        return urlComponents.url ?? requestUrl
    }

    private var allHTTPHeaders: [String: String] {
        var requestHeaders: [String: String] = headers
        switch encoding {
        case .multiPartFormData:
            requestHeaders["Content-Type"] = "multipart/form-data"
        case .requestBody, .queryString:
            requestHeaders["Content-Type"] = "application/json"
        }
        return requestHeaders
    }
}
