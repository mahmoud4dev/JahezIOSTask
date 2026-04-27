//
//  NetworkManager.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol NetworkSendableProtocol {
    func send<T: Codable>(
        model: T.Type,
        endpoint: BaseEndpoint,
        completionHandler: @escaping (Result<T, NetworkError>) -> Void
    )

    func send<T: Codable>(
        model: T.Type,
        endpoint: BaseEndpoint
    ) async throws -> T
}

public final class NetworkManager {
    public static let shared = NetworkManager()

    private var networkService: NetworkServiceProtocol
    private var parser: NetworkParserProtocol

    private init() {
        self.networkService = NetworkService()
        self.parser = NetworkParser()
    }
}

extension NetworkManager: NetworkSendableProtocol {
    public func send<T: Codable>(
        model: T.Type,
        endpoint: BaseEndpoint,
        completionHandler: @escaping (Result<T, NetworkError>) -> Void
    ) {
        networkService.sendRequest(to: endpoint) { [weak self] data, response, error in
            guard let self else { completionHandler(.failure(.connectionFailed)); return }
            let result = self.parser.handleNetworkResponse(
                model: model, data: data, response: response, error: error
            )
            completionHandler(result)
        }
    }

    public func send<T: Codable>(
        model: T.Type,
        endpoint: BaseEndpoint
    ) async throws -> T {
        do {
            let (data, response) = try await networkService.sendRequest(to: endpoint)
            return try await parser.handleNetworkResponse(
                model: model, data: data, response: response, error: nil
            )
        } catch {
            return try await parser.handleNetworkResponse(
                model: model, data: nil, response: nil, error: error
            )
        }
    }
}
