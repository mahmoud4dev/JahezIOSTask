//
//  AppCoordinator.swift
//  JahezTask
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import SwiftUI
import Combine
import CommonModule
import MovieListFeature
import MovieDetailsFeature

class AppCoordinator: ObservableObject, MovieDetailsNavigating, MovieFlow {
    @Published var path = NavigationPath()

    func navigateToMovieDetails(id: Int) {
        path.append(AppRoute.movieDetails(id: id))
    }

    func navigateBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func openDetails(id: Int) {
        navigateToMovieDetails(id: id)
    }
}
