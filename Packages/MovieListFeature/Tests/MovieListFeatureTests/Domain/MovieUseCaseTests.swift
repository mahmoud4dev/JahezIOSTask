//
//  MovieUseCaseTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
import MovieListFeature

final class MovieUseCaseTests: XCTestCase {
    func test_getGenresList_delegatesToRepository_andReturnsValue() async throws {
        // GIVEN
        let repoSpy = MovieRepositorySpy()
        repoSpy.stubGenres = [GenresModel.stub(id: 1, name: "A")]
        let sut = DefaultMovieMovieUseCase(movieRepository: repoSpy)

        // WHEN
        let result = try await sut.getGenresList()

        // THEN
        XCTAssertTrue(repoSpy.isGetGenresListCalled)
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, 1)
    }

    func test_getGenresList_propagatesRepositoryError() async {
        // GIVEN
        let repoSpy = MovieRepositorySpy()
        repoSpy.shouldThrowGetGenresList = true
        let sut = DefaultMovieMovieUseCase(movieRepository: repoSpy)

        // WHEN / THEN
        do {
            _ = try await sut.getGenresList()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(repoSpy.isGetGenresListCalled)
        }
    }

    func test_getMoviesList_delegatesToRepository_withPage() async throws {
        // GIVEN
        let repoSpy = MovieRepositorySpy()
        repoSpy.stubMovies = [MovieListModel.stub(id: 10, title: "Ten")]
        let sut = DefaultMovieMovieUseCase(movieRepository: repoSpy)

        // WHEN
        let result = try await sut.getMoviesList(page: 3)

        // THEN
        XCTAssertTrue(repoSpy.isGetMoviesListCalled)
        XCTAssertEqual(repoSpy.receivedMoviePages, [3])
        XCTAssertEqual(result.first?.id, 10)
    }
}

private final class MovieRepositorySpy: MovieRepositoryProtocol {
    private(set) var isGetGenresListCalled = false
    private(set) var isGetMoviesListCalled = false
    private(set) var receivedMoviePages: [Int] = []

    var shouldThrowGetGenresList = false
    var shouldThrowGetMoviesList = false

    var stubGenres: [GenresModel] = []
    var stubMovies: [MovieListModel] = []

    func getGenresList() async throws -> [GenresModel] {
        isGetGenresListCalled = true
        if shouldThrowGetGenresList { throw TestError.stub }
        return stubGenres
    }

    func getMoviesList(page: Int) async throws -> [MovieListModel] {
        isGetMoviesListCalled = true
        receivedMoviePages.append(page)
        if shouldThrowGetMoviesList { throw TestError.stub }
        return stubMovies
    }
}
