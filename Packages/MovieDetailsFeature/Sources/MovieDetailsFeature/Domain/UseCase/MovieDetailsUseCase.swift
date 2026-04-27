//
//  MovieDetailsUseCase.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol MovieDetailsUseCase {
    func getMovieDetails(id: Int) async throws -> MovieDetailsModel
}

public class DefaultMovieDetailsUseCase: MovieDetailsUseCase {
    private let movieRepository: MovieDetailsRepositoryProtocol

    public init(movieRepository: MovieDetailsRepositoryProtocol) {
        self.movieRepository = movieRepository
    }

    public func getMovieDetails(id: Int) async throws -> MovieDetailsModel {
        return try await movieRepository.getMovieDetails(id: id)
    }
}
