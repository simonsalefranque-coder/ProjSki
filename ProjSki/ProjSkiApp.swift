//
//  ProjSkiApp.swift
//  ProjSki
//
//  Created by etudiant on 01/12/2026.
//

import SwiftUI
import CoreData

@main
struct ProjSkiApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
