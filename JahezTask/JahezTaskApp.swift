//
//  JahezTaskApp.swift
//  JahezTask
//
//  Created by abdallah ragab on 25/04/2026.
//

import SwiftUI
import CoreData

@main
struct JahezTaskApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
