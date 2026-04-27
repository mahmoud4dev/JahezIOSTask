//
//  MoviesLocalServiceManagerTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import CoreData
import XCTest
@testable import MovieListFeature
import PersistenceKit

final class MoviesLocalServiceManagerTests: XCTestCase {
    func test_insertGenresList_thenGetGenresList_returnsInsertedItems() {
        // GIVEN
        let db = InMemoryLocalDbManager(bundle: Bundle(for: CoreDataManager.self))
        let sut = MoviesLocalServiceManager(localDbManager: db)
        let genres = [
            GenresModel.stub(id: 1, name: "Action"),
            GenresModel.stub(id: 2, name: "Comedy")
        ]

        // WHEN
        sut.insertGenresList(items: genres)
        let result = sut.getGenresList()

        // THEN
        XCTAssertEqual(result.count, 2)
        let ids = Set(result.compactMap(\.id))
        XCTAssertEqual(ids, Set([1, 2]))
    }

    func test_insertMoviesList_withPage_thenGetMoviesList_filtersByPage() {
        // GIVEN
        let db = InMemoryLocalDbManager(bundle: Bundle(for: CoreDataManager.self))
        let sut = MoviesLocalServiceManager(localDbManager: db)
        let movies = [
            MovieListModel.stub(id: 10, title: "Ten"),
            MovieListModel.stub(id: 11, title: "Eleven")
        ]

        // WHEN
        sut.insertMoviesList(items: movies, page: 2)
        let page2 = sut.getMoviesList(page: 2)
        let page1 = sut.getMoviesList(page: 1)

        // THEN
        XCTAssertEqual(page2.count, 2)
        let ids = Set(page2.compactMap(\.id))
        XCTAssertEqual(ids, Set([10, 11]))
        XCTAssertTrue(page1.isEmpty)
    }
}

// MARK: - In-memory LocalDbManager (Core Data)

private final class InMemoryLocalDbManager: LocalDbManager {
    private let persistentContainer: NSPersistentContainer
    private var context: NSManagedObjectContext { persistentContainer.viewContext }

    init(bundle: Bundle) {
        guard let modelURL = bundle.url(forResource: "JahezTask", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: modelURL)
        else {
            fatalError("Failed to load Core Data model JahezTask.momd from PersistenceKit bundle.")
        }

        persistentContainer = NSPersistentContainer(name: "JahezTask", managedObjectModel: model)
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        description.shouldAddStoreAsynchronously = false
        persistentContainer.persistentStoreDescriptions = [description]

        persistentContainer.loadPersistentStores { _, error in
            if let error { fatalError("Failed to load in-memory store: \(error)") }
        }
    }

    func saveObjects<T>(_ obj: [T]) {
        do { try context.save() } catch { XCTFail("Failed to save in-memory context: \(error)") }
    }

    func getAllObjects<T>(_ type: T.Type, where query: String?) -> [T] {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: type))
        if let query, !query.isEmpty {
            fetchRequest.predicate = NSPredicate(format: query)
        }
        do { return try context.fetch(fetchRequest) as? [T] ?? [] }
        catch { return [] }
    }

    func createEntity<T>(_: T.Type) -> T {
        guard let entityType = T.self as? NSManagedObject.Type,
              let entity = entityType.init(context: context) as? T
        else { fatalError("T must be an NSManagedObject subclass") }
        return entity
    }
}
