//
//  MovieDetailsModuleDIContainer.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import CommonModule
import NetworkingKit
import PersistenceKit

public class MovieDetailsModuleDIContainer: ModuleRegistration {
    public required init() {}

    public func registerDependencies(container: DIContainer) {
        container.register(MovieDetailsServiceProtocol.self) { _ in
            MovieDetailsService(networkManager: NetworkManager.shared)
        }
        container.register(MovieDetailsLocalServiceProtocol.self) { _ in
            MovieDetailsLocalService(localDbManager: CoreDataManager.shared)
        }
        container.register(MovieDetailsRepositoryProtocol.self) { c in
            MovieDetailsRepository(
                service: c.resolve(MovieDetailsServiceProtocol.self)!,
                localService: c.resolve(MovieDetailsLocalServiceProtocol.self)!
            )
        }
        container.register(MovieDetailsUseCase.self) { c in
            DefaultMovieDetailsUseCase(
                movieRepository: c.resolve(MovieDetailsRepositoryProtocol.self)!
            )
        }
        container.register(MovieDetailsViewModelFactory.self) { c in
            DefaultMovieDetailsViewModelFactory(
                useCase: c.resolve(MovieDetailsUseCase.self)!
            )
        }
    }
}
