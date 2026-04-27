//
//  MovieRepository.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

final class MovieRepository: MovieRepositoryProtocol {
    var movieService: MoviesServiceProtocol
    var movieLocalService: MoviesLocalServiceProtocol
    private var hasMorePages = true

    init(movieService: MoviesServiceProtocol, movieLocalService: MoviesLocalServiceProtocol) {
        self.movieService = movieService
        self.movieLocalService = movieLocalService
    }

    func getGenresList() async throws -> [GenresModel] {
        do {
            let genresDTO = try await movieService.getGenresList()
            let list = genresDTO.map { $0.mapToDomain() }
            movieLocalService.insertGenresList(items: list)
            return list
        } catch {
            return movieLocalService.getGenresList()
        }
    }

    func getMoviesList(page: Int) async throws -> [MovieListModel] {
        guard hasMorePages else { return [] }
        do {
            let movieDTO = try await movieService.getMoviesList(page: page)
            if movieDTO.isEmpty {
                hasMorePages = false
                return []
            }
            let list = movieDTO.map { $0.mapToDomain() }
            movieLocalService.insertMoviesList(items: list, page: page)
            return list
        } catch {
            return movieLocalService.getMoviesList(page: page)
        }
    }
}
