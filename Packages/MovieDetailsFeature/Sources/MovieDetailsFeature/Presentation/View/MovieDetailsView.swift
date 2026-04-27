//
//  MovieDetailsView.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import SwiftUI
import Kingfisher

public struct MovieDetailsView: View {
    @StateObject public var viewModel: MovieDetailsViewModel

    private enum ViewState {
        case loading
        case loaded(MovieDetailsData)
        case empty
    }

    private var state: ViewState {
        if viewModel.loading { return .loading }
        if let details = viewModel.detailsData, details.id != nil { return .loaded(details) }
        return .empty
    }

    public init(viewModel: MovieDetailsViewModel) {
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

            case .loaded(let details):
                DetailsContent(
                    details: details,
                    onBack: { viewModel.movieDetailsNavigator?.navigateBack() },
                    onShare: { }
                )

            case .empty:
                Text("No data available.")
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            viewModel.fetchMovieDetails()
        }
    }
}

private struct DetailsContent: View {
    let details: MovieDetailsData
    let onBack: () -> Void
    let onShare: () -> Void

    private var backdropURL: URL? {
        guard let path = details.backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    private var posterURL: URL? {
        guard let path = details.posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    private var releaseYearMonth: String { String(details.releaseDate?.prefix(7) ?? "") }
    private var genresString: String { details.genres?.compactMap { $0.name }.joined(separator: ", ") ?? "" }
    private var languagesString: String { details.spokenLanguages?.compactMap { $0.name }.joined(separator: ", ") ?? "" }
    private var hasLanguages: Bool { details.spokenLanguages?.isEmpty == false }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                BackdropHeader(backdropURL: backdropURL, onBack: onBack, onShare: onShare)
                PosterHeader(posterURL: posterURL, title: details.title ?? "", releaseYearMonth: releaseYearMonth, genresString: genresString)

                if let overview = details.overview, !overview.isEmpty {
                    Text(overview)
                        .font(.body)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                        .fixedSize(horizontal: false, vertical: true)
                }

                DetailsInfo(
                    homepage: details.homepage,
                    hasLanguages: hasLanguages,
                    languagesString: languagesString,
                    status: details.status,
                    budget: details.budget,
                    runtime: details.runtime,
                    revenue: details.revenue
                )
            }
        }
        .navigationBarHidden(true)
        .edgesIgnoringSafeArea(.top)
    }
}

private struct BackdropHeader: View {
    let backdropURL: URL?
    let onBack: () -> Void
    let onShare: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let url = backdropURL {
                KFImage(url)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: UIScreen.main.bounds.width, height: 300)
                    .clipped()
            } else {
                Color.gray.frame(height: 300)
            }

            HStack {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Back")

                Spacer()

                Button(action: onShare) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Share")
            }
            .padding(.horizontal)
            .padding(.top, 50)
        }
    }
}

private struct PosterHeader: View {
    let posterURL: URL?
    let title: String
    let releaseYearMonth: String
    let genresString: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            if let url = posterURL {
                KFImage(url)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 180)
                    .cornerRadius(8)
            } else {
                Color.gray.frame(width: 120, height: 180).cornerRadius(8)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("\(title) (\(releaseYearMonth))")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text(genresString)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal)
    }
}

private struct DetailsInfo: View {
    let homepage: String?
    let hasLanguages: Bool
    let languagesString: String
    let status: String?
    let budget: Int?
    let runtime: Int?
    let revenue: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let homepage, !homepage.isEmpty {
                HStack(alignment: .top) {
                    Text("Homepage:").fontWeight(.bold).foregroundColor(.white)
                    Link(homepage, destination: URL(string: homepage) ?? URL(string: "https://google.com")!)
                        .foregroundColor(.blue)
                }
            }

            if hasLanguages {
                HStack(alignment: .top) {
                    Text("Languages:").fontWeight(.bold).foregroundColor(.white)
                    Text(languagesString).foregroundColor(.white)
                }
            }

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    if let status {
                        HStack {
                            Text("Status:").fontWeight(.bold).foregroundColor(.white)
                            Text(status).foregroundColor(.white)
                        }
                    }
                    if let budget, budget >= 0 {
                        HStack {
                            Text("Budget:").fontWeight(.bold).foregroundColor(.white)
                            Text("\(budget) $").foregroundColor(.white)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 4) {
                    if let runtime, runtime > 0 {
                        HStack {
                            Text("Runtime:").fontWeight(.bold).foregroundColor(.white)
                            Text("\(runtime) minutes").foregroundColor(.white)
                        }
                    }
                    if let revenue, revenue >= 0 {
                        HStack {
                            Text("Revenue:").fontWeight(.bold).foregroundColor(.white)
                            Text("\(revenue) $").foregroundColor(.white)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 20)
    }
}
