//
//  MovieDTO.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import NetworkingKit

// MARK: - MovieDTO -
struct MovieDTO: Codable, Equatable {
    var dates: DatesDTO?
    var page: Int?
    var results: [MovieListDTO]?
    var totalPages, totalResults: Int?

    enum CodingKeys: String, CodingKey {
        case dates, page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

// MARK: - DatesDTO -
struct DatesDTO: Codable, Equatable {
    var maximum, minimum: String?
}

// MARK: - MovieListDTO -
struct MovieListDTO: Codable, Equatable {
    var adult: Bool?
    var backdropPath: String?
    var genreIDS: [Int]?
    var id: Int?
    var originalLanguage: String?
    var originalTitle, overview: String?
    var popularity: Double?
    var posterPath, releaseDate, title: String?
    var video: Bool?
    var voteAverage: Double?
    var voteCount: Int?

    func mapToDomain() -> MovieListModel {
        let model = MovieListModel()
        if let jsonString = toString(), let domainModel: MovieListModel = jsonString.toObject() {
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

// MARK: - GenresListDTO -
struct GenresListDTO: Codable {
    var genres: [GenresDTO]?
}

// MARK: - GenresDTO -
struct GenresDTO: Codable {
    var id: Int?
    var name: String?

    func mapToDomain() -> GenresModel {
        let model = GenresModel()
        if let jsonString = toString(), let domainModel: GenresModel = jsonString.toObject() {
            return domainModel
        }
        return model
    }
}
