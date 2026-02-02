//
//  EditTicketView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

struct EditTicketView: View {

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var ticket: Ticket
    
    @State private var date: Date
    @State private var total: String
    @State private var category: String

    @State private var showError = false
    @State private var errorMessage = ""

    let categories = ["Despensa", "Recreación", "Escuela", "Básicos"]

    init(ticket: Ticket) {
        self.ticket = ticket
        _date = State(initialValue: ticket.date ?? Date())
        _total = State(initialValue: String(ticket.total))
        _category = State(initialValue: ticket.category ?? "Despensa")
    }

    var body: some View {
            Form {
                Section(header: Text("Editar ticket")) {

                    DatePicker("Fecha",
                               selection: $date,
                               displayedComponents: .date)

                    TextField("Total", text: $total)
                        .keyboardType(.decimalPad)

                    Picker("Categoría", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                }
            }
            .navigationTitle("Editar ticket")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        updateTicket()
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        
    }

    private func updateTicket() {
        guard let value = Double(total), value > 0 else {
            errorMessage = "Ingresa un monto válido mayor a 0."
            showError = true
            return
        }

        ticket.date = date
        ticket.total = value
        ticket.category = category

        do {
            try viewContext.save()
            dismiss()
        } catch {
            errorMessage = "No se pudo actualizar el ticket."
            showError = true
        }
    }
}
