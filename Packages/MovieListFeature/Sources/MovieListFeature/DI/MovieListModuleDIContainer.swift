//
//  MovieListModuleDIContainer.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import CommonModule
import NetworkingKit
import PersistenceKit

public class MovieListModuleDIContainer: ModuleRegistration {
    public required init() {}

    public func registerDependencies(container: DIContainer) {
        container.register(MoviesServiceProtocol.self) { _ in
            MoviesService(networkManager: NetworkManager.shared)
        }
        container.register(MoviesLocalServiceProtocol.self) { _ in
            MoviesLocalServiceManager(localDbManager: CoreDataManager.shared)
        }
        container.register(MovieRepositoryProtocol.self) { c in
            MovieRepository(
                movieService: c.resolve(MoviesServiceProtocol.self)!,
                movieLocalService: c.resolve(MoviesLocalServiceProtocol.self)!
            )
        }
        container.register(MovieMovieUseCase.self) { c in
            DefaultMovieMovieUseCase(
                movieRepository: c.resolve(MovieRepositoryProtocol.self)!
            )
        }
        // .container scope = singleton so list state is preserved when navigating back
        container.register(MovieViewModel.self, scope: .container) { c in
            MainActor.assumeIsolated {
                MovieViewModel(MovieUseCase: c.resolve(MovieMovieUseCase.self)!)
            }
        }
    }
}
