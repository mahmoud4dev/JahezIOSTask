//
//  CoreDataManager.swift
//  PersistenceKit
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import CoreData
import Foundation

public final class CoreDataManager: LocalDbManager {
    public static let shared = CoreDataManager()

    private let persistentContainer: NSPersistentContainer

    private init() {
        guard
            let modelURL = Bundle.module.url(forResource: "JahezTask", withExtension: "momd"),
            let model = NSManagedObjectModel(contentsOf: modelURL)
        else {
            fatalError("Core Data model 'JahezTask.momd' not found in PersistenceKit Bundle.module")
        }
        persistentContainer = NSPersistentContainer(name: "JahezTask", managedObjectModel: model)
        persistentContainer.loadPersistentStores { _, error in
            if let error { fatalError("Core Data store failed to load: \(error)") }
        }
    }

    private var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    public func createEntity<T>(_: T.Type) -> T {
        guard let entityType = T.self as? NSManagedObject.Type,
              let entity = entityType.init(context: context) as? T
        else { fatalError("T must conform to NSManagedObject") }
        return entity
    }

    public func saveObjects<T>(_ obj: [T]) {
        guard let managedObjects = obj as? [NSManagedObject] else { return }
        do {
            managedObjects.forEach { context.insert($0) }
            try context.save()
        } catch {
            print("Error saving objects: \(error)")
        }
    }

    public func getAllObjects<T>(_ type: T.Type, where query: String? = nil) -> [T] {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: type))
        if let query { fetchRequest.predicate = NSPredicate(format: query) }
        do {
            return try context.fetch(fetchRequest) as? [T] ?? []
        } catch {
            print("Error fetching objects: \(error)")
            return []
        }
    }

    public func deleteObject<T>(_ predicate: NSPredicate, withType type: T.Type) {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: type))
        fetchRequest.predicate = predicate
        do {
            if let results = try context.fetch(fetchRequest) as? [NSManagedObject],
               let objectToDelete = results.first
            {
                context.delete(objectToDelete)
                try context.save()
            }
        } catch {
            print("Error deleting object: \(error)")
        }
    }

    public func deleteObjects<T>(data: [T]) {
        guard let managedObjects = data as? [NSManagedObject] else { return }
        do {
            managedObjects.forEach { context.delete($0) }
            try context.save()
        } catch {
            print("Error deleting objects: \(error)")
        }
    }

    public func deleteAllObject<T>(predicate: NSPredicate?, withType type: T.Type) {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: type))
        fetchRequest.predicate = predicate
        do {
            if let results = try context.fetch(fetchRequest) as? [NSManagedObject] {
                results.forEach { context.delete($0) }
                try context.save()
            }
        } catch {
            print("Error deleting all objects: \(error)")
        }
    }

    public func deleteAllObjects() {
        let entities = persistentContainer.managedObjectModel.entities
        for entity in entities {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entity.name ?? "")
            do {
                if let results = try context.fetch(fetchRequest) as? [NSManagedObject] {
                    results.forEach { context.delete($0) }
                }
            } catch {
                print("Error deleting all objects for entity \(entity.name ?? ""): \(error)")
            }
        }
        do { try context.save() } catch { print("Error saving after deleteAllObjects: \(error)") }
    }
}
