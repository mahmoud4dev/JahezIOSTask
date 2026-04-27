//
//  MovieDetailsModel.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

// MARK: - MovieDetailsModel -
public struct MovieDetailsModel: Codable {
    public var adult: Bool?
    public var backdropPath: String?
    public var belongsToCollection: BelongsToCollection?
    public var budget: Int?
    public var genres: [Genre]?
    public var homepage: String?
    public var id: Int?
    public var imdbID: String?
    public var originCountry: [String]?
    public var originalLanguage, originalTitle, overview: String?
    public var popularity: Double?
    public var posterPath: String?
    public var productionCompanies: [ProductionCompany]?
    public var productionCountries: [ProductionCountry]?
    public var releaseDate: String?
    public var revenue, runtime: Int?
    public var spokenLanguages: [SpokenLanguage]?
    public var status, tagline, title: String?
    public var video: Bool?
    public var voteAverage: Double?
    public var voteCount: Int?

    public init(
        adult: Bool? = nil,
        backdropPath: String? = nil,
        belongsToCollection: BelongsToCollection? = nil,
        budget: Int? = nil,
        genres: [Genre]? = nil,
        homepage: String? = nil,
        id: Int? = nil,
        imdbID: String? = nil,
        originCountry: [String]? = nil,
        originalLanguage: String? = nil,
        originalTitle: String? = nil,
        overview: String? = nil,
        popularity: Double? = nil,
        posterPath: String? = nil,
        productionCompanies: [ProductionCompany]? = nil,
        productionCountries: [ProductionCountry]? = nil,
        releaseDate: String? = nil,
        revenue: Int? = nil,
        runtime: Int? = nil,
        spokenLanguages: [SpokenLanguage]? = nil,
        status: String? = nil,
        tagline: String? = nil,
        title: String? = nil,
        video: Bool? = nil,
        voteAverage: Double? = nil,
        voteCount: Int? = nil
    ) {
        self.adult = adult
        self.backdropPath = backdropPath
        self.belongsToCollection = belongsToCollection
        self.budget = budget
        self.genres = genres
        self.homepage = homepage
        self.id = id
        self.imdbID = imdbID
        self.originCountry = originCountry
        self.originalLanguage = originalLanguage
        self.originalTitle = originalTitle
        self.overview = overview
        self.popularity = popularity
        self.posterPath = posterPath
        self.productionCompanies = productionCompanies
        self.productionCountries = productionCountries
        self.releaseDate = releaseDate
        self.revenue = revenue
        self.runtime = runtime
        self.spokenLanguages = spokenLanguages
        self.status = status
        self.tagline = tagline
        self.title = title
        self.video = video
        self.voteAverage = voteAverage
        self.voteCount = voteCount
    }

    public func mapToPresentation() -> MovieDetailsData {
        let model = MovieDetailsData()
        if let jsonString = toString(), let domainModel: MovieDetailsData = jsonString.toObject() {
            return domainModel
        }
        return model
    }

    enum CodingKeys: String, CodingKey {
        case adult
        case backdropPath = "backdrop_path"
        case belongsToCollection = "belongs_to_collection"
        case budget, genres, homepage, id
        case imdbID = "imdb_id"
        case originCountry = "origin_country"
        case originalLanguage = "original_language"
        case originalTitle = "original_title"
        case overview, popularity
        case posterPath = "poster_path"
        case productionCompanies = "production_companies"
        case productionCountries = "production_countries"
        case releaseDate = "release_date"
        case revenue, runtime
        case spokenLanguages = "spoken_languages"
        case status, tagline, title, video
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
}

// MARK: - BelongsToCollection -
public struct BelongsToCollection: Codable {
    public var id: Int?
    public var name, posterPath, backdropPath: String?

    public init(id: Int? = nil, name: String? = nil, posterPath: String? = nil, backdropPath: String? = nil) {
        self.id = id; self.name = name; self.posterPath = posterPath; self.backdropPath = backdropPath
    }

    enum CodingKeys: String, CodingKey {
        case id, name
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
    }
}

// MARK: - Genre -
public struct Genre: Codable {
    public var id: Int?
    public var name: String?

    public init(id: Int? = nil, name: String? = nil) {
        self.id = id; self.name = name
    }
}

// MARK: - ProductionCompany -
public struct ProductionCompany: Codable {
    public var id: Int?
    public var logoPath, name, originCountry: String?

    public init(id: Int? = nil, logoPath: String? = nil, name: String? = nil, originCountry: String? = nil) {
        self.id = id; self.logoPath = logoPath; self.name = name; self.originCountry = originCountry
    }

    enum CodingKeys: String, CodingKey {
        case id
        case logoPath = "logo_path"
        case name
        case originCountry = "origin_country"
    }
}

// MARK: - ProductionCountry -
public struct ProductionCountry: Codable {
    public var iso3166_1, name: String?

    public init(iso3166_1: String? = nil, name: String? = nil) {
        self.iso3166_1 = iso3166_1; self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case iso3166_1 = "iso_3166_1"
        case name
    }
}

// MARK: - SpokenLanguage -
public struct SpokenLanguage: Codable {
    public var englishName, iso639_1, name: String?

    public init(englishName: String? = nil, iso639_1: String? = nil, name: String? = nil) {
        self.englishName = englishName; self.iso639_1 = iso639_1; self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case englishName = "english_name"
        case iso639_1 = "iso_639_1"
        case name
    }
}
