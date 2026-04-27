//
//  MovieViewModel.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import Combine
import CommonModule

public enum MovieItem {
    case movie(MovieListData)
    case genres(GenresData)
}

@MainActor
public class MovieViewModel: NSObject, ObservableObject {
    @Published public var error: Error?
    @Published public var loading: Bool = false
    @Published public var items: [MovieItem] = []
    @Published public var movies: [MovieListData] = []
    @Published public var genres: [GenresData] = []
    public var currentPage: Int = 1

    public var movieFlow: (any MovieFlow)?
    public weak var movieDetailsNavigator: (any MovieDetailsNavigating)?
    private let MovieUseCase: any MovieMovieUseCase

    public init(MovieUseCase: any MovieMovieUseCase) {
        self.MovieUseCase = MovieUseCase
    }
}

extension MovieViewModel {
    public func fetchMoviesAndGenresData() {
        guard !loading else { return }
        loading = true

        Task {
            do {
                async let GenresResult = MovieUseCase.getGenresList()
                async let MovieResult = MovieUseCase.getMoviesList(page: currentPage)

                let (GenresData, moviesData) = try await (GenresResult, MovieResult)

                let newMovies = moviesData.map { $0.mapToPresentation() }
                let newGenres = GenresData.map { $0.mapToPresentation() }

                self.movies.append(contentsOf: newMovies)
                self.genres = newGenres
                self.currentPage += 1
            } catch {
                self.error = error
            }
            loading = false
        }
    }

    public func fetchMoviesData() {
        guard !loading else { return }
        loading = true

        Task {
            do {
                async let MovieResult = MovieUseCase.getMoviesList(page: currentPage)
                let moviesData = try await MovieResult
                let newMovies = moviesData.map { $0.mapToPresentation() }
                self.movies.append(contentsOf: newMovies)
                self.currentPage += 1
            } catch {
                self.error = error
            }
            loading = false
        }
    }

    public func fetchMoviesDataForFristTime() {
        fetchMoviesAndGenresData()
    }
}
