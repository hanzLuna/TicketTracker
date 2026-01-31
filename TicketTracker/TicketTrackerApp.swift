//
//  TicketTrackerApp.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

@main
struct TicketTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
