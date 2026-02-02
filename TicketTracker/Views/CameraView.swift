//
//  CameraView.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import SwiftUI
import UIKit
import Vision
import CoreData

struct CameraView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var showCamera = false
    @State private var image: UIImage?
    @State private var detectedTotal: Double?
    @State private var detectedDate: Date?

    var body: some View {
        Color.clear
            .onAppear {
                showCamera = true
            }
            .fullScreenCover(isPresented: $showCamera) {
                ImagePicker(image: $image)
            }
            .onChange(of: image) {
                guard let image = image else {
                    dismiss()
                    return
                }

                OCRService.recognizeText(from: image) { text in
                    DispatchQueue.main.async {
                        detectedTotal = OCRService.extractTotal(from: text)
                        detectedDate = OCRService.extractDate(from: text)

                        NotificationCenter.default.post(
                            name: .didProcessTicket,
                            object: nil,
                            userInfo: [
                                "image": image,
                                "total": detectedTotal as Any,
                                "date": detectedDate as Any
                            ]
                        )

                        dismiss()
                    }
                }
            }
    }
}

struct ImagePicker: UIViewControllerRepresentable {

    @Environment(\.dismiss) private var dismiss
    @Binding var image: UIImage?

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController,
                                context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject,
                       UINavigationControllerDelegate,
                       UIImagePickerControllerDelegate {

        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {

            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }

            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
