//
//  TicketTrackerApp.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

@available(iOS 17.0, *)
@main
struct TicketTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                    .environment(\.managedObjectContext,
                                 persistenceController.container.viewContext)
        }
    }
}
