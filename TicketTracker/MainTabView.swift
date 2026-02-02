//
//  MainTabView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

enum ActiveSheet: Identifiable {
    case camera
    case confirm

    var id: Int {
        hashValue
    }
}

struct MainTabView: View {

    @State private var activeSheet: ActiveSheet?
    @State private var capturedImage: UIImage?
    @State private var detectedTotal: Double?
    @State private var detectedDate: Date?

    var body: some View {
        ZStack {

            TabView {
                HomeView()
                    .tabItem {
                        Label("Tickets", systemImage: "list.bullet")
                    }

                Text("Reportes (próximamente)")
                    .tabItem {
                        Label("Reportes", systemImage: "chart.bar")
                    }
            }

            // ➕ Botón flotante
            Button {
                activeSheet = .camera
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(.blue)
                    .shadow(radius: 6)
            }
            .accessibilityLabel("Agregar ticket")
            .position(
                x: UIScreen.main.bounds.midX,
                y: UIScreen.main.bounds.height - 110
            )
        }
        .onReceive(NotificationCenter.default.publisher(for: .didProcessTicket)) { notification in
            capturedImage = notification.userInfo?["image"] as? UIImage
            detectedTotal = notification.userInfo?["total"] as? Double
            detectedDate = notification.userInfo?["date"] as? Date

            if capturedImage != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    activeSheet = .confirm
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .camera:
                CameraView()

            case .confirm:
                if let image = capturedImage {
                    ConfirmTicketView(
                        image: image,
                        initialTotal: detectedTotal,
                        initialDate: detectedDate
                    )
                    .environment(\.managedObjectContext,
                                 PersistenceController.shared.container.viewContext)
                }
            }
        }
    }
}
