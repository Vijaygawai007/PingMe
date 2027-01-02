//
//  Persistence_Controller.swift
//  PingMe
//
//  Created by Vijay on 31/12/26.
//
internal import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Transaction_DataModel")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Core Data failed to load: \(error), \(error.userInfo)")
            } else {
                print("Core Data loaded: \(storeDescription.url?.path ?? "unknown")")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func save() {
        let context = container.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
            print("save done persistence")
        } catch let error as NSError {
            print("Failed to save Core Data context: \(error), \(error.userInfo)")
        }
    }
}
