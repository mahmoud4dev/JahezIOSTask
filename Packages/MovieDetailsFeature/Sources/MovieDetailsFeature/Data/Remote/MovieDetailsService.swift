//
//  MovieDetailsService.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import NetworkingKit

protocol MovieDetailsServiceProtocol {
    func getMovieDetails(id: Int) async throws -> MovieDetailsDTO
}

final class MovieDetailsService: MovieDetailsServiceProtocol {
    var networkManager: NetworkSendableProtocol

    init(networkManager: NetworkSendableProtocol) {
        self.networkManager = networkManager
    }

    func getMovieDetails(id: Int) async throws -> MovieDetailsDTO {
        let endpoint = MovieDetailsEndPoint.getMovieDetails(id: id)
        return try await networkManager.send(model: MovieDetailsDTO.self, endpoint: endpoint)
    }
}
