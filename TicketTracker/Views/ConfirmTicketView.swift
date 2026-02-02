//
//  ConfirmTicketView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 01/02/26.
//

import SwiftUI
import CoreData

struct ConfirmTicketView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var context

    let image: UIImage
    let initialTotal: Double?
    let initialDate: Date?

    @State private var total: String
    @State private var date: Date
    @State private var category = "Despensa"

    let categories = ["Despensa", "Escuela", "Recreación", "Básicos"]

    init(image: UIImage,
         initialTotal: Double?,
         initialDate: Date?) {

        self.image = image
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

                Section {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(12)
                }

                Section("Detalles") {

                    TextField("Total", text: $total)
                        .keyboardType(.decimalPad)

                    DatePicker("Fecha",
                               selection: $date,
                               displayedComponents: .date)

                    Picker("Categoría", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                }
            }
            .navigationTitle("Confirmar ticket")
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        saveTicket()
                        dismiss()
                    }
                }
            }
            
        }
    }

    private func saveTicket() {
        let ticket = Ticket(context: context)
        ticket.date = date
        ticket.category = category
        ticket.total = Double(total) ?? 0
        ticket.id = UUID()

        try? context.save()
    }
}
