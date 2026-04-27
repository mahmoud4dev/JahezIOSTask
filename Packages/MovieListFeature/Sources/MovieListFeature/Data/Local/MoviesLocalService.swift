//
//  MoviesLocalService.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import PersistenceKit

protocol MoviesLocalServiceProtocol {
    func getGenresList() -> [GenresModel]
    func insertGenresList(items: [GenresModel])
    func getMoviesList(page: Int) -> [MovieListModel]
    func insertMoviesList(items: [MovieListModel], page: Int)
}

class MoviesLocalServiceManager: MoviesLocalServiceProtocol {
    var localDbManager: LocalDbManager

    init(localDbManager: LocalDbManager) {
        self.localDbManager = localDbManager
    }

    func getGenresList() -> [GenresModel] {
        let result: [GenresLocal] = localDbManager.getAllObjects(GenresLocal.self, where: "")
        return result.map { mapGenresToDomain($0) }
    }

    func insertGenresList(items: [GenresModel]) {
        let entities = items.map { item -> GenresLocal in
            let entity = localDbManager.createEntity(GenresLocal.self)
            populateGenres(entity, with: item)
            return entity
        }
        localDbManager.saveObjects(entities)
    }

    func getMoviesList(page: Int) -> [MovieListModel] {
        let result: [MovieLocal] = localDbManager.getAllObjects(MovieLocal.self, where: "page == \(page)")
        return result.map { mapMovieToDomain($0) }
    }

    func insertMoviesList(items: [MovieListModel], page: Int) {
        let entities = items.map { item -> MovieLocal in
            let entity = localDbManager.createEntity(MovieLocal.self)
            populateMovie(entity, with: item, pageNo: page)
            return entity
        }
        localDbManager.saveObjects(entities)
    }

    private func mapGenresToDomain(_ local: GenresLocal) -> GenresModel {
        GenresModel(id: Int(local.id), name: local.name)
    }

    private func populateGenres(_ entity: GenresLocal, with model: GenresModel) {
        entity.id = Int64(model.id ?? 0)
        entity.name = model.name
    }

    private func mapMovieToDomain(_ local: MovieLocal) -> MovieListModel {
        var model = MovieListModel()
        model.id = Int(local.id)
        model.title = local.title
        model.posterPath = local.posterPath
        model.releaseDate = local.releaseDate
        return model
    }

    private func populateMovie(_ entity: MovieLocal, with model: MovieListModel, pageNo: Int) {
        entity.id = Int64(model.id ?? 0)
        entity.title = model.title
        entity.posterPath = model.posterPath
        entity.releaseDate = model.releaseDate
        entity.page = Int64(pageNo)
    }
}
