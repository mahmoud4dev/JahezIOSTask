//
//  MovieModel.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

// MARK: - MovieModel -
public struct MovieModel: Codable, Equatable {
    public var dates: DatesModel?
    public var page: Int?
    public var results: [MovieListModel]?
    public var totalPages, totalResults: Int?

    public init(dates: DatesModel? = nil, page: Int? = nil, results: [MovieListModel]? = nil, totalPages: Int? = nil, totalResults: Int? = nil) {
        self.dates = dates; self.page = page; self.results = results; self.totalPages = totalPages; self.totalResults = totalResults
    }

    enum CodingKeys: String, CodingKey {
        case dates, page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

// MARK: - DatesModel -
public struct DatesModel: Codable, Equatable {
    public var maximum, minimum: String?

    public init(maximum: String? = nil, minimum: String? = nil) {
        self.maximum = maximum; self.minimum = minimum
    }
}

// MARK: - MovieListModel -
public struct MovieListModel: Codable, Equatable {
    public var adult: Bool?
    public var backdropPath: String?
    public var genreIDS: [Int]?
    public var id: Int?
    public var originalLanguage: String?
    public var originalTitle, overview: String?
    public var popularity: Double?
    public var posterPath, releaseDate, title: String?
    public var video: Bool?
    public var voteAverage: Double?
    public var voteCount: Int?

    public init(
        adult: Bool? = nil, backdropPath: String? = nil, genreIDS: [Int]? = nil,
        id: Int? = nil, originalLanguage: String? = nil, originalTitle: String? = nil,
        overview: String? = nil, popularity: Double? = nil, posterPath: String? = nil,
        releaseDate: String? = nil, title: String? = nil, video: Bool? = nil,
        voteAverage: Double? = nil, voteCount: Int? = nil
    ) {
        self.adult = adult; self.backdropPath = backdropPath; self.genreIDS = genreIDS
        self.id = id; self.originalLanguage = originalLanguage; self.originalTitle = originalTitle
        self.overview = overview; self.popularity = popularity; self.posterPath = posterPath
        self.releaseDate = releaseDate; self.title = title; self.video = video
        self.voteAverage = voteAverage; self.voteCount = voteCount
    }

    public func mapToPresentation() -> MovieListData {
        let model = MovieListData()
        if let jsonString = toString(), let domainModel: MovieListData = jsonString.toObject() {
            return domainModel
        }
        return model
    }

    enum CodingKeys: String, CodingKey {
        case adult
        case backdropPath = "backdrop_path"
        case genreIDS = "genre_ids"
        case id
        case originalLanguage = "original_language"
        case originalTitle = "original_title"
        case overview, popularity
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case title, video
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
}

// MARK: - GenresListModel -
public struct GenresListModel: Codable {
    public var genres: [GenresModel]?

    public init(genres: [GenresModel]? = nil) { self.genres = genres }
}

// MARK: - GenresModel -
public struct GenresModel: Codable {
    public var id: Int?
    public var name: String?

    public init(id: Int? = nil, name: String? = nil) {
        self.id = id; self.name = name
    }

    public func mapToPresentation() -> GenresData {
        let model = GenresData()
        if let jsonString = toString(), let domainModel: GenresData = jsonString.toObject() {
            return domainModel
        }
        return model
    }
}
