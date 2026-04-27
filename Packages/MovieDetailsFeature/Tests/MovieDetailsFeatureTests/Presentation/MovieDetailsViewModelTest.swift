//
//  MovieDetailsViewModelTests.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 26/04/2026.
//

import XCTest
@preconcurrency import Combine
import MovieDetailsFeature

final class MovieDetailsViewModelTests: XCTestCase {

    @MainActor
    func test_fetchMovieDetails_success_setsDetails_andResetsLoading() async {
        // GIVEN
        let useCaseSpy = MovieDetailsUseCaseSpy()
        useCaseSpy.mockDetails = MovieDetailsModel.stub(id: 123, title: "Details Title", overview: "Overview")
        let sut = MovieDetailsViewModel(movieId: 123, movieDetailsUseCase: useCaseSpy)
        var cancellables = Set<AnyCancellable>()

        let loadingFinished = expectation(description: "loading finished")
        let detailsSet = expectation(description: "details set")

        sut.$loading
            .dropFirst()
            .sink { isLoading in if isLoading == false { loadingFinished.fulfill() } }
            .store(in: &cancellables)

        sut.$detailsData
            .dropFirst()
            .sink { details in if details != nil { detailsSet.fulfill() } }
            .store(in: &cancellables)

        // WHEN
        sut.fetchMovieDetails()

        // THEN
        await fulfillment(of: [loadingFinished, detailsSet], timeout: 2.0)

        XCTAssertNil(sut.error)
        XCTAssertTrue(useCaseSpy.isGetMovieDetailsCalled)
        XCTAssertEqual(useCaseSpy.receivedIds, [123])
        XCTAssertEqual(sut.detailsData?.id, 123)
        XCTAssertEqual(sut.detailsData?.title, "Details Title")
        XCTAssertEqual(sut.detailsData?.overview, "Overview")
    }

    @MainActor
    func test_fetchMovieDetails_failure_setsError_andResetsLoading() async {
        // GIVEN
        let useCaseSpy = MovieDetailsUseCaseSpy()
        useCaseSpy.shouldThrowGetMovieDetails = true
        let sut = MovieDetailsViewModel(movieId: 999, movieDetailsUseCase: useCaseSpy)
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
        sut.fetchMovieDetails()

        // THEN
        await fulfillment(of: [loadingFinished, errorSet], timeout: 2.0)

        XCTAssertEqual(sut.error as? TestError, .stub)
        XCTAssertTrue(useCaseSpy.isGetMovieDetailsCalled)
        XCTAssertEqual(useCaseSpy.receivedIds, [999])
        XCTAssertNil(sut.detailsData)
    }

}
