//
//  MovieDetailsLocalService.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import PersistenceKit

protocol MovieDetailsLocalServiceProtocol {
    func getMovieDetails(id: Int) -> MovieDetailsModel
    func insertMovieDetails(_ item: MovieDetailsModel)
}

class MovieDetailsLocalService: MovieDetailsLocalServiceProtocol {
    var localDbManager: LocalDbManager

    init(localDbManager: LocalDbManager) {
        self.localDbManager = localDbManager
    }

    func getMovieDetails(id: Int) -> MovieDetailsModel {
        guard let result = localDbManager.getAllObjects(MovieDetailsLocal.self, where: "id == \(id)").first else {
            return MovieDetailsModel()
        }
        return mapDetailsToDomain(result)
    }

    func insertMovieDetails(_ item: MovieDetailsModel) {
        if let existing = localDbManager.getAllObjects(MovieDetailsLocal.self, where: "id == \(item.id ?? 0)").first {
            populateDetails(existing, with: item, movieId: item.id ?? 0)
            localDbManager.saveObjects([existing])
        } else {
            let entity = localDbManager.createEntity(MovieDetailsLocal.self)
            populateDetails(entity, with: item, movieId: item.id ?? 0)
            localDbManager.saveObjects([entity])
        }
    }

    private func mapDetailsToDomain(_ local: MovieDetailsLocal) -> MovieDetailsModel {
        var model = MovieDetailsModel(
            budget: Int(local.budget),
            genres: local.genres as? [Genre],
            homepage: local.homepage,
            overview: local.overview,
            posterPath: local.posterPath,
            releaseDate: local.releaseDate,
            revenue: Int(local.revenue),
            runtime: Int(local.runtime),
            spokenLanguages: local.spokenLanguages as? [SpokenLanguage],
            status: local.status,
            title: local.title
        )
        model.id = Int(local.id)
        return model
    }

    private func populateDetails(_ entity: MovieDetailsLocal, with model: MovieDetailsModel, movieId: Int) {
        entity.posterPath = model.posterPath
        entity.releaseDate = model.releaseDate
        entity.overview = model.overview
        entity.runtime = Int64(model.runtime ?? 0)
        entity.id = Int64(movieId)
        entity.budget = Int64(model.budget ?? 0)
        entity.homepage = model.homepage
        entity.revenue = Int64(model.revenue ?? 0)
        entity.status = model.status
        entity.title = model.title
    }
}
