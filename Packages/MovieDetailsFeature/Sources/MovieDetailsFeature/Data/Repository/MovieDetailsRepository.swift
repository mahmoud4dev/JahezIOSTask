//
//  MovieDetailsRepository.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

final class MovieDetailsRepository: MovieDetailsRepositoryProtocol {
    var service: MovieDetailsServiceProtocol
    var localService: MovieDetailsLocalServiceProtocol

    init(service: MovieDetailsServiceProtocol, localService: MovieDetailsLocalServiceProtocol) {
        self.service = service
        self.localService = localService
    }

    func getMovieDetails(id: Int) async throws -> MovieDetailsModel {
        do {
            let movieDetailsDTO = try await service.getMovieDetails(id: id)
            let model = movieDetailsDTO.mapToDomain()
            localService.insertMovieDetails(model)
            return model
        } catch {
            return localService.getMovieDetails(id: id)
        }
    }
}
