//
//  TestUtilities.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import Foundation
import MovieDetailsFeature

enum TestError: Error, Equatable {
    case stub
}

extension MovieDetailsModel {
    static func stub(id: Int = 1, title: String = "Test Movie", overview: String = "Overview") -> MovieDetailsModel {
        var model = MovieDetailsModel()
        model.id = id
        model.title = title
        model.overview = overview
        return model
    }
}
