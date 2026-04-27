//
//  MovieRepositoryTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
@testable import MovieListFeature
import NetworkingKit

final class MovieRepositoryTests: XCTestCase {
    func test_getGenresList_success_returnsRemoteMappedModels_andWritesToLocalCache() async {
        // GIVEN
        let serviceSpy = MoviesServiceSpy()
        serviceSpy.mockGenres = [
            GenresDTO.stub(id: 1, name: "Action"),
            GenresDTO.stub(id: 2, name: "Comedy")
        ]
        let localSpy = MoviesLocalServiceSpy()
        let sut = MovieRepository(movieService: serviceSpy, movieLocalService: localSpy)

        // WHEN
        let result = await sut.getGenresList()

        // THEN
        XCTAssertTrue(serviceSpy.isGetGenresListCalled)
        XCTAssertTrue(localSpy.isInsertGenresCalled)
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.first?.id, 1)
        XCTAssertEqual(localSpy.insertedGenres.count, 2)
        XCTAssertEqual(localSpy.insertedGenres.first?.id, 1)
    }

    func test_getGenresList_failure_fallsBackToLocal_andDoesNotWriteCache() async {
        // GIVEN
        let serviceSpy = MoviesServiceSpy()
        serviceSpy.shouldThrowGetGenresList = true
        let localSpy = MoviesLocalServiceSpy()
        var local = GenresModel()
        local.id = 99
        local.name = "Local"
        localSpy.stubGenres = [local]
        let sut = MovieRepository(movieService: serviceSpy, movieLocalService: localSpy)

        // WHEN
        let result = await sut.getGenresList()

        // THEN
        XCTAssertTrue(serviceSpy.isGetGenresListCalled)
        XCTAssertFalse(localSpy.isInsertGenresCalled)
        XCTAssertEqual(result.first?.id, 99)
        XCTAssertEqual(result.first?.name, "Local")
    }

    func test_getMoviesList_success_returnsRemoteMappedModels_andWritesToLocalCacheWithPage() async {
        // GIVEN
        let serviceSpy = MoviesServiceSpy()
        serviceSpy.mockMovies = [
            MovieListDTO.stub(id: 10, title: "Ten"),
            MovieListDTO.stub(id: 11, title: "Eleven")
        ]
        let localSpy = MoviesLocalServiceSpy()
        let sut = MovieRepository(movieService: serviceSpy, movieLocalService: localSpy)

        // WHEN
        let result = await sut.getMoviesList(page: 2)

        // THEN
        XCTAssertTrue(serviceSpy.isGetMoviesListCalled)
        XCTAssertEqual(serviceSpy.receivedMoviePages, [2])
        XCTAssertTrue(localSpy.isInsertMoviesCalled)
        XCTAssertEqual(localSpy.insertedMoviesPage, 2)
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.first?.id, 10)
    }

    func test_getMoviesList_whenRemoteReturnsEmpty_marksNoMorePages_andSkipsFutureRemoteCalls() async {
        let serviceSpy = MoviesServiceSpy()
        serviceSpy.mockMovies = []

        let localSpy = MoviesLocalServiceSpy()
        let sut = MovieRepository(movieService: serviceSpy, movieLocalService: localSpy)

        let first = await sut.getMoviesList(page: 1)
        let second = await sut.getMoviesList(page: 2)

        XCTAssertTrue(first.isEmpty)
        XCTAssertTrue(second.isEmpty)
        XCTAssertEqual(serviceSpy.getMoviesListCallCount, 1)
        XCTAssertFalse(localSpy.isInsertMoviesCalled)
    }

    func test_getMoviesList_failure_fallsBackToLocal() async {
        // GIVEN
        let serviceSpy = MoviesServiceSpy()
        serviceSpy.shouldThrowGetMoviesList = true
        let localSpy = MoviesLocalServiceSpy()
        var local = MovieListModel()
        local.id = 77
        local.title = "Local"
        localSpy.stubMoviesByPage[3] = [local]
        let sut = MovieRepository(movieService: serviceSpy, movieLocalService: localSpy)

        // WHEN
        let result = await sut.getMoviesList(page: 3)

        // THEN
        XCTAssertTrue(serviceSpy.isGetMoviesListCalled)
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, 77)
        XCTAssertEqual(result.first?.title, "Local")
    }
}

// MARK: - Spies

private final class MoviesServiceSpy: MoviesServiceProtocol {
    private(set) var isGetGenresListCalled = false
    private(set) var isGetMoviesListCalled = false
    private(set) var getMoviesListCallCount = 0
    private(set) var receivedMoviePages: [Int] = []

    var shouldThrowGetGenresList = false
    var shouldThrowGetMoviesList = false

    var mockGenres: [GenresDTO] = []
    var mockMovies: [MovieListDTO] = []

    func getGenresList() async throws -> [GenresDTO] {
        isGetGenresListCalled = true
        if shouldThrowGetGenresList { throw TestError.stub }
        return mockGenres
    }

    func getMoviesList(page: Int) async throws -> [MovieListDTO] {
        isGetMoviesListCalled = true
        getMoviesListCallCount += 1
        receivedMoviePages.append(page)
        if shouldThrowGetMoviesList { throw TestError.stub }
        return mockMovies
    }
}

private final class MoviesLocalServiceSpy: MoviesLocalServiceProtocol {
    private(set) var isInsertGenresCalled = false
    private(set) var isInsertMoviesCalled = false
    private(set) var insertedGenres: [GenresModel] = []
    private(set) var insertedMovies: [MovieListModel] = []
    private(set) var insertedMoviesPage: Int?

    var stubGenres: [GenresModel] = []
    var stubMoviesByPage: [Int: [MovieListModel]] = [:]

    func getGenresList() -> [GenresModel] { stubGenres }

    func insertGenresList(items: [GenresModel]) {
        isInsertGenresCalled = true
        insertedGenres = items
    }

    func getMoviesList(page: Int) -> [MovieListModel] { stubMoviesByPage[page] ?? [] }

    func insertMoviesList(items: [MovieListModel], page: Int) {
        isInsertMoviesCalled = true
        insertedMovies = items
        insertedMoviesPage = page
    }
}
