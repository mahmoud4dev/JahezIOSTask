//
//  MovieViewModelTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
@preconcurrency import Combine
import MovieListFeature
import CommonModule

final class MovieViewModelTests: XCTestCase {
    @MainActor
    func test_fetchMoviesAndGenresData_success_updatesState() async {
        // GIVEN
        let useCaseSpy = MovieUseCaseSpy()
        useCaseSpy.mockGenres = [
            GenresModel.stub(id: 28, name: "Action"),
            GenresModel.stub(id: 35, name: "Comedy")
        ]
        useCaseSpy.mockMovies = [
            MovieListModel.stub(id: 1, title: "Movie 1"),
            MovieListModel.stub(id: 2, title: "Movie 2")
        ]
        let sut = MovieViewModel(MovieUseCase: useCaseSpy)
        var cancellables = Set<AnyCancellable>()

        let loadingFinished = expectation(description: "loading finished")
        let moviesUpdated = expectation(description: "movies updated")
        let genresUpdated = expectation(description: "genres updated")

        sut.$loading
            .dropFirst()
            .sink { isLoading in if isLoading == false { loadingFinished.fulfill() } }
            .store(in: &cancellables)

        sut.$movies
            .dropFirst()
            .sink { movies in if movies.count == 2 { moviesUpdated.fulfill() } }
            .store(in: &cancellables)

        sut.$genres
            .dropFirst()
            .sink { genres in if genres.count == 2 { genresUpdated.fulfill() } }
            .store(in: &cancellables)

        // WHEN
        sut.fetchMoviesAndGenresData()

        // THEN
        await fulfillment(of: [loadingFinished, moviesUpdated, genresUpdated], timeout: 2.0)

        XCTAssertNil(sut.error)
        XCTAssertTrue(useCaseSpy.isGetGenresListCalled)
        XCTAssertTrue(useCaseSpy.isGetMoviesListCalled)
        XCTAssertEqual(useCaseSpy.getMoviesListCallCount, 1)
        XCTAssertEqual(useCaseSpy.receivedPages, [1])
        XCTAssertEqual(sut.currentPage, 2)
        XCTAssertEqual(sut.movies.count, 2)
        XCTAssertEqual(sut.genres.count, 2)
        XCTAssertEqual(sut.movies.first?.id, 1)
        XCTAssertEqual(sut.movies.first?.title, "Movie 1")
        XCTAssertEqual(sut.genres.first?.id, 28)
        XCTAssertEqual(sut.genres.first?.name, "Action")
    }

    @MainActor
    func test_fetchMoviesAndGenresData_failure_setsError_andDoesNotIncrementPage() async {
        // GIVEN
        let useCaseSpy = MovieUseCaseSpy()
        useCaseSpy.mockGenres = [GenresModel.stub(id: 1, name: "Any")]
        useCaseSpy.shouldThrowGetMoviesList = true
        let sut = MovieViewModel(MovieUseCase: useCaseSpy)
        var cancellables = Set<AnyCancellable>()

        let loadingFinished = expectation(description: "loading finished")
        let errorSet = expectation(description: "error set")

        sut.$loading
            .dropFirst()
            .sink { isLoading in if isLoading == false { loadingFinished.fulfill() } }
            .store(in: &cancellables)

        sut.$error
            .dropFirst()
            .sink { error in if error != nil { errorSet.fulfill() } }
            .store(in: &cancellables)

        // WHEN
        sut.fetchMoviesAndGenresData()

        // THEN
        await fulfillment(of: [loadingFinished, errorSet], timeout: 2.0)

        XCTAssertEqual(sut.error as? TestError, .stub)
        XCTAssertTrue(useCaseSpy.isGetGenresListCalled)
        XCTAssertTrue(useCaseSpy.isGetMoviesListCalled)
        XCTAssertEqual(useCaseSpy.getMoviesListCallCount, 1)
        XCTAssertEqual(sut.currentPage, 1)
        XCTAssertTrue(sut.movies.isEmpty)
        XCTAssertTrue(sut.genres.isEmpty)
    }

    @MainActor
    func test_fetchMoviesData_success_appendsMovies_andIncrementsPage() async {
        // GIVEN
        let useCaseSpy = MovieUseCaseSpy()
        useCaseSpy.mockMovies = [MovieListModel.stub(id: 10, title: "Ten")]
        let sut = MovieViewModel(MovieUseCase: useCaseSpy)
        var cancellables = Set<AnyCancellable>()

        let loadingFinished = expectation(description: "loading finished")
        let moviesUpdated = expectation(description: "movies updated")

        sut.$loading
            .dropFirst()
            .sink { isLoading in if isLoading == false { loadingFinished.fulfill() } }
            .store(in: &cancellables)

        sut.$movies
            .dropFirst()
            .sink { movies in if movies.count == 1 { moviesUpdated.fulfill() } }
            .store(in: &cancellables)

        // WHEN
        sut.fetchMoviesData()

        // THEN
        await fulfillment(of: [loadingFinished, moviesUpdated], timeout: 2.0)

        XCTAssertNil(sut.error)
        XCTAssertTrue(useCaseSpy.isGetMoviesListCalled)
        XCTAssertEqual(useCaseSpy.getMoviesListCallCount, 1)
        XCTAssertEqual(useCaseSpy.receivedPages, [1])
        XCTAssertEqual(sut.currentPage, 2)
        XCTAssertEqual(sut.movies.count, 1)
        XCTAssertEqual(sut.movies.first?.id, 10)
        XCTAssertEqual(sut.movies.first?.title, "Ten")
    }

    @MainActor
    func test_fetchMoviesData_whileLoading_doesNotStartSecondRequest() async {
        // GIVEN
        let useCaseSpy = MovieUseCaseSpy()
        useCaseSpy.delayNanoseconds = 200_000_000
        useCaseSpy.mockMovies = [MovieListModel.stub(id: 1, title: "Delayed")]
        let sut = MovieViewModel(MovieUseCase: useCaseSpy)
        var cancellables = Set<AnyCancellable>()

        let loadingFinished = expectation(description: "loading finished")
        sut.$loading
            .dropFirst()
            .sink { isLoading in if isLoading == false { loadingFinished.fulfill() } }
            .store(in: &cancellables)

        // WHEN
        sut.fetchMoviesData()
        sut.fetchMoviesData()

        // THEN
        await fulfillment(of: [loadingFinished], timeout: 3.0)

        XCTAssertEqual(useCaseSpy.getMoviesListCallCount, 1)
        XCTAssertEqual(sut.currentPage, 2)
        XCTAssertEqual(sut.movies.count, 1)
    }
}
