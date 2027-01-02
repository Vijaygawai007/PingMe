//
//  PingMeApp.swift
//  PingMe
//
//  Created by Vijay on 10/12/26.
//
import SwiftUI
internal import CoreData

@main
struct PingMeApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
