//
//  HomeView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

struct HomeView: View {

    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Ticket.date, ascending: false)],
        animation: .default
    )
    private var tickets: FetchedResults<Ticket>
    @State private var showingAddTicket = false
    
    var body: some View {
        NavigationStack {
            VStack {
                if tickets.isEmpty {
                    emptyState
                } else {
                    ticketList
                }
            }
            .navigationTitle("Mis tickets")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTicket = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .sheet(isPresented: $showingAddTicket) {
                        AddTicketView()
                            .environment(\.managedObjectContext, viewContext)
                    }
                }
            }
        }
    }
}

//Preview

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environment(\.managedObjectContext,
                          PersistenceController.preview.container.viewContext)
    }
}


extension HomeView {

    private var ticketList: some View {
        List {
            ForEach(tickets) { ticket in
                NavigationLink {
                    EditTicketView(ticket: ticket)
                        .environment(\.managedObjectContext, viewContext)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(ticket.category ?? "Sin categoría")
                            .font(.headline)

                        Text(ticket.date ?? Date(), style: .date)
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text("$\(ticket.total, specifier: "%.2f")")
                            .font(.title3)
                            .bold()
                    }
                    .padding(.vertical, 4)
                }
            }
            .onDelete(perform: deleteTickets)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.gray)

            Text("Aún no tienes tickets")
                .font(.title3)
                .bold()

            Text("Presiona + para agregar tu primer gasto")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
    }
    
    private func deleteTickets(at offsets: IndexSet) {
        offsets.map { tickets[$0] }.forEach(viewContext.delete)

        do {
            try viewContext.save()
        } catch {
            print("Error al eliminar ticket")
        }
    }
}
