//
//  MovieRepositoryProtocol.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol MovieRepositoryProtocol {
    func getGenresList() async throws -> [GenresModel]
    func getMoviesList(page: Int) async throws -> [MovieListModel]
}
