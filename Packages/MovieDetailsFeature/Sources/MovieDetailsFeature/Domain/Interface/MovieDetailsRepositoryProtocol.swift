//
//  MovieDetailsRepositoryProtocol.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation

public protocol MovieDetailsRepositoryProtocol {
    func getMovieDetails(id: Int) async throws -> MovieDetailsModel
}
