//
//  MovieDetailsUseCaseSpy.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import Foundation
import MovieDetailsFeature

final class MovieDetailsUseCaseSpy: MovieDetailsUseCase {
    private(set) var isGetMovieDetailsCalled = false
    private(set) var receivedIds: [Int] = []

    var shouldThrowGetMovieDetails = false
    var delayNanoseconds: UInt64 = 0
    var mockDetails = MovieDetailsModel()

    func getMovieDetails(id: Int) async throws -> MovieDetailsModel {
        isGetMovieDetailsCalled = true
        receivedIds.append(id)
        if delayNanoseconds > 0 { try? await Task.sleep(nanoseconds: delayNanoseconds) }
        if shouldThrowGetMovieDetails { throw TestError.stub }
        return mockDetails
    }
}
