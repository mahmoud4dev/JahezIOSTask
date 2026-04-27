//
//  MoviesEndPoint.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import NetworkingKit

enum MoviesEndPoint: BaseEndpoint {
    case getGenresList
    case getMoviesList(page: Int)

    var path: String {
        switch self {
        case .getGenresList:
            return "genre/movie/list"
        case .getMoviesList:
            return "discover/movie"
        }
    }

    var method: HTTPMethod { .get }

    var parameters: Parameters {
        switch self {
        case .getGenresList:
            return [:]
        case .getMoviesList(let page):
            return [
                "page": page,
                "include_adult": false,
                "sort_by": "popularity.desc"
            ]
        }
    }

    var headers: Headers {
        return [
            "accept": "application/json",
            "Authorization": "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI4NDY0ZGMwMjljM2Y5ODc5ODk2ZmEwY2MyZmU5NGEwZSIsIm5iZiI6MTczODI1MDQyMS40MjIwMDAyLCJzdWIiOiI2NzliOThiNWQwNGIwM2JkOWYzNDZhMTgiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.QeiM7LqAj7hyc9Z3c0MCG1B8b62FTBY3ptngjXZAQz4"
        ]
    }
}
