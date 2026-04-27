//
//  MovieDetailsUseCaseTests.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
import MovieDetailsFeature

final class MovieDetailsUseCaseTests: XCTestCase {
    func test_getMovieDetails_delegatesToRepository_withId_andReturnsValue() async throws {
        // GIVEN
        let repoSpy = MovieDetailsRepositorySpy()
        repoSpy.stubDetails = MovieDetailsModel.stub(id: 123, title: "Title")
        let sut = DefaultMovieDetailsUseCase(movieRepository: repoSpy)

        // WHEN
        let result = try await sut.getMovieDetails(id: 123)

        // THEN
        XCTAssertTrue(repoSpy.isGetMovieDetailsCalled)
        XCTAssertEqual(repoSpy.receivedDetailsIds, [123])
        XCTAssertEqual(result.id, 123)
        XCTAssertEqual(result.title, "Title")
    }

    func test_getMovieDetails_propagatesRepositoryError() async {
        // GIVEN
        let repoSpy = MovieDetailsRepositorySpy()
        repoSpy.shouldThrowGetMovieDetails = true
        let sut = DefaultMovieDetailsUseCase(movieRepository: repoSpy)

        // WHEN / THEN
        do {
            _ = try await sut.getMovieDetails(id: 1)
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(repoSpy.isGetMovieDetailsCalled)
        }
    }
}

private final class MovieDetailsRepositorySpy: MovieDetailsRepositoryProtocol {
    private(set) var isGetMovieDetailsCalled = false
    private(set) var receivedDetailsIds: [Int] = []

    var shouldThrowGetMovieDetails = false
    var stubDetails = MovieDetailsModel()

    func getMovieDetails(id: Int) async throws -> MovieDetailsModel {
        isGetMovieDetailsCalled = true
        receivedDetailsIds.append(id)
        if shouldThrowGetMovieDetails { throw TestError.stub }
        return stubDetails
    }
}
