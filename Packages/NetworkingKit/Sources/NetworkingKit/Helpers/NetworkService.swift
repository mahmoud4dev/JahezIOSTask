//
//  NetworkService.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public typealias NetworkRequestCompletion = (Data?, URLResponse?, Error?) -> Void

protocol NetworkServiceProtocol {
    func sendRequest(to endPoint: BaseEndpoint, completion: @escaping NetworkRequestCompletion)
    func sendRequest(to endPoint: BaseEndpoint) async throws -> (Data, URLResponse)
}

final class NetworkService: NetworkServiceProtocol {
    private let networkClient: NetworkServiceProtocol

    init(networkClient: NetworkServiceProtocol = URLSession(configuration: .default)) {
        self.networkClient = networkClient
    }

    func sendRequest(to endPoint: BaseEndpoint, completion: @escaping NetworkRequestCompletion) {
        networkClient.sendRequest(to: endPoint, completion: completion)
    }

    func sendRequest(to endPoint: BaseEndpoint) async throws -> (Data, URLResponse) {
        try await networkClient.sendRequest(to: endPoint)
    }
}

extension URLSession: NetworkServiceProtocol {
    func sendRequest(to endPoint: BaseEndpoint, completion: @escaping NetworkRequestCompletion) {
        let request = endPoint.urlRequest
        dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                NetworkLogger.log(request: request)
                completion(data, response, error)
                NetworkLogger.log(response: response, data: data)
                if let error { NetworkLogger.log(error: error) }
            }
        }.resume()
    }

    func sendRequest(to endPoint: BaseEndpoint) async throws -> (Data, URLResponse) {
        let request = endPoint.urlRequest
        do {
            let (data, response) = try await data(for: request)
            NetworkLogger.log(request: request)
            NetworkLogger.log(response: response, data: data)
            return (data, response)
        } catch {
            NetworkLogger.log(error: error)
            throw error
        }
    }
}
