//
//  MoviesService.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import NetworkingKit

protocol MoviesServiceProtocol {
    func getGenresList() async throws -> [GenresDTO]
    func getMoviesList(page: Int) async throws -> [MovieListDTO]
}

final class MoviesService: MoviesServiceProtocol {
    var networkManager: NetworkSendableProtocol

    init(networkManager: NetworkSendableProtocol) {
        self.networkManager = networkManager
    }

    func getGenresList() async throws -> [GenresDTO] {
        let genres: GenresListDTO = try await networkManager.send(
            model: GenresListDTO.self,
            endpoint: MoviesEndPoint.getGenresList
        )
        return genres.genres ?? []
    }

    func getMoviesList(page: Int) async throws -> [MovieListDTO] {
        let movies: MovieDTO = try await networkManager.send(
            model: MovieDTO.self,
            endpoint: MoviesEndPoint.getMoviesList(page: page)
        )
        return movies.results ?? []
    }
}
