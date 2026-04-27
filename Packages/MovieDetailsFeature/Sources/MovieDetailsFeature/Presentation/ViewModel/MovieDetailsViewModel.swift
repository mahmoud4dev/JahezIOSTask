//
//  MovieDetailsViewModel.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import Combine
import CommonModule

@MainActor
public class MovieDetailsViewModel: ObservableObject {
    @Published public var error: Error?
    @Published public var loading: Bool = false
    @Published public var detailsData: MovieDetailsData?

    public var movieId: Int
    private let movieDetailsUseCase: any MovieDetailsUseCase
    public weak var movieDetailsNavigator: (any MovieDetailsNavigating)?

    public init(movieId: Int, movieDetailsUseCase: any MovieDetailsUseCase) {
        self.movieId = movieId
        self.movieDetailsUseCase = movieDetailsUseCase
    }
}

extension MovieDetailsViewModel {
    public func fetchMovieDetails() {
        loading = true
        Task {
            do {
                let movieDetailsResult = try await movieDetailsUseCase.getMovieDetails(id: movieId)
                let movieDetailsData = movieDetailsResult.mapToPresentation()
                detailsData = movieDetailsData
            } catch {
                self.error = error
            }
            loading = false
        }
    }
}
