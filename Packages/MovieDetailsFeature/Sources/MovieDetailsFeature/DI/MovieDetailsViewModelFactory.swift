//
//  MovieDetailsViewModelFactory.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import CommonModule

public protocol MovieDetailsViewModelFactory {
    @MainActor func makeViewModel(movieId: Int) -> MovieDetailsViewModel
}

final class DefaultMovieDetailsViewModelFactory: MovieDetailsViewModelFactory {
    private let useCase: any MovieDetailsUseCase

    init(useCase: any MovieDetailsUseCase) {
        self.useCase = useCase
    }

    @MainActor
    func makeViewModel(movieId: Int) -> MovieDetailsViewModel {
        MovieDetailsViewModel(movieId: movieId, movieDetailsUseCase: useCase)
    }
}
