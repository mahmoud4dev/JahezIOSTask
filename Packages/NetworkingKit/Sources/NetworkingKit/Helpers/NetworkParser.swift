//
//  NetworkParser.swift
//  NetworkingKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

protocol NetworkParserProtocol {
    func handleNetworkResponse<T: Codable>(
        model: T.Type,
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<T, NetworkError>

    func handleNetworkResponse<T: Codable>(
        model: T.Type,
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) async throws -> T
}

final class NetworkParser: NetworkParserProtocol {
    func handleNetworkResponse<T: Codable>(
        model: T.Type,
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<T, NetworkError> {
        do {
            let model = try handleResponse(model: model, data: data, response: response, error: error)
            return .success(model)
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.connectionFailed)
        }
    }

    func handleNetworkResponse<T: Codable>(
        model: T.Type,
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) async throws -> T {
        try handleResponse(model: model, data: data, response: response, error: error)
    }

    private func handleResponse<T: Codable>(
        model: T.Type,
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) throws -> T {
        if error != nil { throw NetworkError.connectionFailed }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.connectionFailed
        }

        switch httpResponse.statusCode {
        case 200...299:
            return try parseData(model: model, data: data)
        case 401:
            throw NetworkError.authenticationError
        case 400...499:
            throw NetworkError.badRequest
        case 500...599:
            throw NetworkError.serverError
        case 600:
            throw NetworkError.outdated
        default:
            throw NetworkError.connectionFailed
        }
    }

    private func parseData<T: Codable>(model _: T.Type, data: Data?) throws -> T {
        guard let data else { throw NetworkError.noData }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw NetworkError.unableToDecode
        }
    }
}
