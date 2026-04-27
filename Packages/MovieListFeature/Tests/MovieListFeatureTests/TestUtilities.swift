//
//  TestUtilities.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import Foundation
import MovieListFeature

enum TestError: Error, Equatable {
    case stub
}

extension GenresModel {
    static func stub(id: Int = 1, name: String = "Action") -> GenresModel {
        var model = GenresModel()
        model.id = id
        model.name = name
        return model
    }
}

extension MovieListModel {
    static func stub(id: Int = 1, title: String = "Test Movie", overview: String = "Overview") -> MovieListModel {
        var model = MovieListModel()
        model.id = id
        model.title = title
        model.overview = overview
        model.genreIDS = []
        return model
    }
}

extension GenresDTO {
    static func stub(id: Int = 1, name: String = "Action") -> GenresDTO {
        var dto = GenresDTO()
        dto.id = id
        dto.name = name
        return dto
    }
}

extension MovieListDTO {
    static func stub(id: Int = 1, title: String = "Test Movie") -> MovieListDTO {
        var dto = MovieListDTO()
        dto.id = id
        dto.title = title
        return dto
    }
}
