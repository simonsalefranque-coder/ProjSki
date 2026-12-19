//
//  GestionCoreData.swift
//  ProjSki
//

import Foundation
import CoreData
class GestionCoreData{
      static var persistentContainer: NSPersistentContainer = {
     
        let container = NSPersistentContainer(name: "ProjSki")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    static func saveContext () {
        let context = GestionCoreData.persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}
