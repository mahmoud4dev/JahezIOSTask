//
//  MovieView.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import SwiftUI
import Kingfisher

public struct MovieView: View {
    @StateObject public var viewModel: MovieViewModel
    @State private var searchText: String = ""
    @State private var selectedGenreId: Int? = nil
    @State private var didInitialLoad = false

    private enum ViewState {
        case loading
        case empty
        case content
    }

    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var filteredMovies: [MovieListData] {
        var result = viewModel.movies
        if let genreId = selectedGenreId {
            result = result.filter { $0.genreIDS?.contains(genreId) ?? false }
        }
        if !searchText.isEmpty {
            result = result.filter { ($0.title ?? "").localizedCaseInsensitiveContains(searchText) }
        }
        return result
    }

    private var state: ViewState {
        if viewModel.loading && viewModel.movies.isEmpty { return .loading }
        if didInitialLoad && !viewModel.loading && viewModel.movies.isEmpty { return .empty }
        return .content
    }

    public init(viewModel: MovieViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch state {
            case .loading:
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(2)

            case .empty:
                Text("No data available.")
                    .foregroundColor(.white)
                    .padding(.horizontal)

            case .content:
                MovieListContent(
                    searchText: $searchText,
                    selectedGenreId: $selectedGenreId,
                    genres: viewModel.genres,
                    movies: filteredMovies,
                    columns: columns,
                    onMovieTap: { movie in
                        if let id = movie.id {
                            viewModel.movieFlow?.openDetails(id: id)
                        }
                    },
                    onNearEndAppear: { index, totalCount in
                        if searchText.isEmpty && index >= totalCount - 3 {
                            viewModel.fetchMoviesData()
                        }
                    }
                )
            }
        }
        .task {
            didInitialLoad = true
            viewModel.fetchMoviesDataForFristTime()
        }
    }
}

private struct MovieListContent: View {
    @Binding var searchText: String
    @Binding var selectedGenreId: Int?
    let genres: [GenresData]
    let movies: [MovieListData]
    let columns: [GridItem]
    let onMovieTap: (MovieListData) -> Void
    let onNearEndAppear: (_ index: Int, _ totalCount: Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SearchBar(text: $searchText)
                .padding(.horizontal)

            Text("Watch New Movies")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.0))
                .padding(.horizontal)

            GenresBar(genres: genres, selectedGenreId: $selectedGenreId)

            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(movies.enumerated()), id: \.offset) { index, movie in
                        MovieCard(movie: movie)
                            .onTapGesture { onMovieTap(movie) }
                            .onAppear { onNearEndAppear(index, movies.count) }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.top)
    }
}

private struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            TextField(
                "",
                text: $text,
                prompt: Text("Search TMDB").foregroundColor(.gray)
            )
            .foregroundColor(.white)
            .padding(.horizontal, 10)

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark").foregroundColor(.white)
                }
            } else {
                Image(systemName: "xmark").foregroundColor(.white)
            }
        }
        .padding(10)
        .background(Color(white: 0.15))
    }
}

private struct GenresBar: View {
    let genres: [GenresData]
    @Binding var selectedGenreId: Int?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(genres, id: \.id) { genre in
                    let isSelected = selectedGenreId == genre.id
                    Text(genre.name ?? "")
                        .font(.subheadline)
                        .foregroundColor(isSelected ? .black : .white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(isSelected ? Color(red: 1.0, green: 0.8, blue: 0.0) : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 1.0, green: 0.8, blue: 0.0), lineWidth: 1)
                        )
                        .cornerRadius(16)
                        .onTapGesture {
                            selectedGenreId = (selectedGenreId == genre.id) ? nil : genre.id
                        }
                }
            }
            .padding(.horizontal)
        }
    }
}

public struct MovieCard: View {
    public let movie: MovieListData

    public init(movie: MovieListData) { self.movie = movie }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let posterPath = movie.posterPath, let url = URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)") {
                KFImage(url)
                    .resizable()
                    .placeholder { Color.gray }
                    .aspectRatio(0.7, contentMode: .fit)
            } else {
                Color.gray.aspectRatio(0.7, contentMode: .fit)
            }

            Text(movie.title ?? "")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            if let year = movie.releaseDate?.prefix(4) {
                Text(String(year))
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
}
