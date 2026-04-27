//
//  MovieUseCaseSpy.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import Foundation
import MovieListFeature

final class MovieUseCaseSpy: MovieMovieUseCase {
    private(set) var isGetGenresListCalled = false
    private(set) var isGetMoviesListCalled = false
    private(set) var getMoviesListCallCount = 0
    private(set) var receivedPages: [Int] = []

    var shouldThrowGetGenresList = false
    var shouldThrowGetMoviesList = false
    var delayNanoseconds: UInt64 = 0

    var mockGenres: [GenresModel] = []
    var mockMovies: [MovieListModel] = []

    func getGenresList() async throws -> [GenresModel] {
        isGetGenresListCalled = true
        if delayNanoseconds > 0 { try? await Task.sleep(nanoseconds: delayNanoseconds) }
        if shouldThrowGetGenresList { throw TestError.stub }
        return mockGenres
    }

    func getMoviesList(page: Int) async throws -> [MovieListModel] {
        isGetMoviesListCalled = true
        getMoviesListCallCount += 1
        receivedPages.append(page)
        if delayNanoseconds > 0 { try? await Task.sleep(nanoseconds: delayNanoseconds) }
        if shouldThrowGetMoviesList { throw TestError.stub }
        return mockMovies
    }
}
