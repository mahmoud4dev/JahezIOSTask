//
//  MovieDetailsEndPoint.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import NetworkingKit

enum MovieDetailsEndPoint: BaseEndpoint {
    case getMovieDetails(id: Int)

    var path: String {
        switch self {
        case .getMovieDetails(let id):
            return "movie/\(id)"
        }
    }

    var method: HTTPMethod { .get }

    var parameters: Parameters { [:] }

    var headers: Headers {
        return [
            "accept": "application/json",
            "Authorization": "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI4NDY0ZGMwMjljM2Y5ODc5ODk2ZmEwY2MyZmU5NGEwZSIsIm5iZiI6MTczODI1MDQyMS40MjIwMDAyLCJzdWIiOiI2NzliOThiNWQwNGIwM2JkOWYzNDZhMTgiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.QeiM7LqAj7hyc9Z3c0MCG1B8b62FTBY3ptngjXZAQz4"
        ]
    }
}
