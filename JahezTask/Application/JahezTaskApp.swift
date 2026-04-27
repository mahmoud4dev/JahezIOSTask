//
//  JahezTaskApp.swift
//  JahezTask
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import SwiftUI
import Combine
import CommonModule
import MovieListFeature
import MovieDetailsFeature

@main
struct JahezTaskApp: App {
    @StateObject private var coordinator = AppCoordinator()

    init() {
        DIContainer.shared.addModule(MovieListModuleDIContainer())
        DIContainer.shared.addModule(MovieDetailsModuleDIContainer())
        DIContainer.shared.registerModules()
    }

    var body: some Scene {
        WindowGroup {
            if let viewModel = DIContainer.shared.resolve(MovieViewModel.self) {
                AppRootView(viewModel: viewModel, coordinatorPath: $coordinator.path, coordinator: coordinator)
            } else {
                Text("Error initializing app")
            }
        }
    }
}

private struct AppRootView: View {
    let viewModel: MovieViewModel
    var coordinatorPath: Binding<NavigationPath>
    let coordinator: AppCoordinator

    var body: some View {
        NavigationStack(path: coordinatorPath) {
            MovieView(viewModel: viewModel)
                .onAppear {
                    viewModel.movieFlow = coordinator
                    viewModel.movieDetailsNavigator = coordinator
                    viewModel.fetchMoviesDataForFristTime()
                }
                .navigationDestination(for: AppRoute.self) { route in
                    movieDetailsDestination(for: route)
                }
        }
    }

    @ViewBuilder
    private func movieDetailsDestination(for route: AppRoute) -> some View {
        if case .movieDetails(let id) = route,
           let factory = DIContainer.shared.resolve(MovieDetailsViewModelFactory.self) {
            let vm = factory.makeViewModel(movieId: id)
            MovieDetailsView(viewModel: vm)
                .onAppear {
                    vm.movieDetailsNavigator = coordinator
                }
        } else {
            EmptyView()
        }
    }
}
