//
//  AddTicketView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import CoreData

struct AddTicketView: View {

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let initialTotal: Double?
    let initialDate: Date?

    
    @State private var date = Date()
    @State private var total = ""
    @State private var category = "Despensa"
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showCancelAlert = false

    let categories = ["Despensa", "Recreación", "Escuela", "Básicos"]

    init(initialTotal: Double? = nil, initialDate: Date? = nil) {
        self.initialTotal = initialTotal
        self.initialDate = initialDate

        _total = State(
            initialValue: initialTotal != nil
            ? String(format: "%.2f", initialTotal!)
            : ""
        )
        _date = State(initialValue: initialDate ?? Date())
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Información del ticket")) {

                    DatePicker("Fecha",
                               selection: $date,
                               displayedComponents: .date)

                    TextField("Total",
                              text: $total)
                        .keyboardType(.decimalPad)

                    Picker("Categoría", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                }
            }
            .navigationTitle("Nuevo ticket")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        showCancelAlert = true
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveTicket()
                    }
                    .disabled(!isFormValid)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .alert("Descartar ticket", isPresented: $showCancelAlert) {
                Button("Seguir editando", role: .cancel) {}
                Button("Descartar", role: .destructive) {
                    dismiss()
                }
            } message: {
                Text("Los cambios no se guardarán.")
            }
        }
    }

    private func saveTicket() {
        guard let value = Double(total), value > 0 else {
            errorMessage = "Ingresa un monto válido mayor a 0."
            showError = true
            return
        }

        let newTicket = Ticket(context: viewContext)
        newTicket.id = UUID()
        newTicket.date = date
        newTicket.category = category
        newTicket.total = value

        do {
            try viewContext.save()
            dismiss()
        } catch {
            errorMessage = "No se pudo guardar el ticket. Intenta de nuevo."
            showError = true
        }
    }
    
    private var isFormValid: Bool {
        if let value = Double(total), value > 0 {
            return true
        }
        return false
    }
}

#Preview {
    AddTicketView(initialTotal: nil, initialDate: nil)

}
