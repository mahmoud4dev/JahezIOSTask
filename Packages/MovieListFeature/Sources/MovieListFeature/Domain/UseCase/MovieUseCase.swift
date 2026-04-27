//
//  MovieUseCase.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol MovieMovieUseCase {
    func getGenresList() async throws -> [GenresModel]
    func getMoviesList(page: Int) async throws -> [MovieListModel]
}

public class DefaultMovieMovieUseCase: MovieMovieUseCase {
    private let movieRepository: MovieRepositoryProtocol

    public init(movieRepository: MovieRepositoryProtocol) {
        self.movieRepository = movieRepository
    }

    public func getGenresList() async throws -> [GenresModel] {
        return try await movieRepository.getGenresList()
    }

    public func getMoviesList(page: Int) async throws -> [MovieListModel] {
        return try await movieRepository.getMoviesList(page: page)
    }
}
