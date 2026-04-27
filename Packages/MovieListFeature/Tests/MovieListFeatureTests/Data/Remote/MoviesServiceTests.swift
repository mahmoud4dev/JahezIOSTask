//
//  MoviesServiceTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
@testable import MovieListFeature
import NetworkingKit

final class MoviesServiceTests: XCTestCase {
    func test_getGenresList_success_returnsGenres_andCallsNetworkWithCorrectEndpoint() async throws {
        // GIVEN
        let networkSpy = NetworkSendableSpy()
        var list = GenresListDTO()
        list.genres = [
            GenresDTO.stub(id: 1, name: "Action"),
            GenresDTO.stub(id: 2, name: "Comedy")
        ]
        networkSpy.stubbedResponse = list
        let sut = MoviesService(networkManager: networkSpy)

        // WHEN
        let result = try await sut.getGenresList()

        // THEN
        XCTAssertTrue(networkSpy.isSendAsyncCalled)
        XCTAssertEqual(networkSpy.lastEndpointPath, "genre/movie/list")
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.first?.id, 1)
        XCTAssertEqual(result.first?.name, "Action")
    }

    func test_getGenresList_failure_throws_andStillCallsNetwork() async {
        let networkSpy = NetworkSendableSpy()
        networkSpy.errorToThrow = NetworkError.connectionFailed

        let sut = MoviesService(networkManager: networkSpy)

        do {
            _ = try await sut.getGenresList()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(networkSpy.isSendAsyncCalled)
            XCTAssertEqual(networkSpy.lastEndpointPath, "genre/movie/list")
        }
    }

    func test_getMoviesList_success_returnsMovies_andCapturesPageParameter() async throws {
        // GIVEN
        let networkSpy = NetworkSendableSpy()
        var movie = MovieDTO()
        movie.results = [
            MovieListDTO.stub(id: 10, title: "Ten"),
            MovieListDTO.stub(id: 11, title: "Eleven")
        ]
        networkSpy.stubbedResponse = movie
        let sut = MoviesService(networkManager: networkSpy)

        // WHEN
        let result = try await sut.getMoviesList(page: 3)

        // THEN
        XCTAssertTrue(networkSpy.isSendAsyncCalled)
        XCTAssertEqual(networkSpy.lastEndpointPath, "discover/movie")
        XCTAssertEqual(networkSpy.lastEndpointParameters?["page"] as? Int, 3)
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.first?.id, 10)
        XCTAssertEqual(result.first?.title, "Ten")
    }
}

// MARK: - Spy

private final class NetworkSendableSpy: NetworkSendableProtocol {
    private(set) var isSendAsyncCalled = false
    private(set) var lastEndpoint: (any BaseEndpoint)?

    var stubbedResponse: Any?
    var errorToThrow: Error?

    var lastEndpointPath: String? { lastEndpoint?.path }
    var lastEndpointParameters: Parameters? { lastEndpoint?.parameters }

    func send<T: Codable>(
        model: T.Type,
        endpoint: any BaseEndpoint,
        completionHandler: @escaping (Result<T, NetworkError>) -> Void
    ) {
        isSendAsyncCalled = true
        lastEndpoint = endpoint
        if let error = errorToThrow as? NetworkError { completionHandler(.failure(error)); return }
        if let typed = stubbedResponse as? T { completionHandler(.success(typed)) }
        else { completionHandler(.failure(.unableToDecode)) }
    }

    func send<T: Codable>(model: T.Type, endpoint: any BaseEndpoint) async throws -> T {
        isSendAsyncCalled = true
        lastEndpoint = endpoint
        if let error = errorToThrow { throw error }
        guard let typed = stubbedResponse as? T else { throw NetworkError.unableToDecode }
        return typed
    }
}
