//
//  OCRService.swift
//  TicketTracker
//
//  Created by Hannia Mascareñas on 31/01/26.
//

import Vision
import UIKit

final class OCRService {

    static func recognizeText(from image: UIImage,
                              completion: @escaping (String) -> Void) {

        guard let cgImage = image.cgImage else {
            completion("")
            return
        }

        let request = VNRecognizeTextRequest { request, error in
            guard error == nil else {
                completion("")
                return
            }

            let observations = request.results as? [VNRecognizedTextObservation] ?? []

            let text = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            .joined(separator: "\n")

            completion(text)
        }

        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["es", "en"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
    
    static func extractTotal(from text: String) -> Double? {
        let lines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        // 1️⃣ Prioridad alta: líneas con TOTAL / PAGAR / IMPORTE
        let priorityKeywords = ["TOTAL", "IMPORTE", "PAGAR", "A PAGAR"]

        for line in lines.reversed() {
            let upperLine = line.uppercased()

            if priorityKeywords.contains(where: { upperLine.contains($0) }) {
                if let amount = extractAmount(from: line) {
                    return amount
                }
            }
        }

        // 2️⃣ Fallback: tomar el monto MÁS GRANDE del ticket
        var maxAmount: Double?

        for line in lines {
            if let amount = extractAmount(from: line) {
                if maxAmount == nil || amount > maxAmount! {
                    maxAmount = amount
                }
            }
        }

        return maxAmount
    }

    private static func extractAmount(from text: String) -> Double? {
        let pattern = #"([0-9]+[.,][0-9]{2})"#

        if let regex = try? NSRegularExpression(pattern: pattern) {
            let range = NSRange(text.startIndex..., in: text)

            if let match = regex.firstMatch(in: text, range: range),
               let valueRange = Range(match.range(at: 1), in: text) {

                let valueString = String(text[valueRange])
                    .replacingOccurrences(of: ",", with: ".")

                return Double(valueString)
            }
        }

        return nil
    }
    
    static func extractDate(from text: String) -> Date? {
        let lines = text
            .components(separatedBy: .newlines)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.twoDigitStartDate = Calendar.current.date(from: DateComponents(year: 2000))

        let formats: [(regex: String, dateFormat: String)] = [
            (#"(\d{2}/\d{2}/\d{2})"#,  "dd/MM/yy"),
            (#"(\d{2}/\d{2}/\d{4})"#, "dd/MM/yyyy"),
            (#"(\d{2}-\d{2}-\d{2})"#,  "dd-MM-yy"),
            (#"(\d{2}-\d{2}-\d{4})"#, "dd-MM-yyyy"),
            (#"(\d{4}-\d{2}-\d{2})"#, "yyyy-MM-dd")
        ]

        for line in lines {
            // 🔑 Limpieza OCR: quitamos TODO menos números y separadores
            let cleanedLine = line
                .replacingOccurrences(of: "[^0-9/\\-]", with: "",
                                      options: .regularExpression)

            for format in formats {
                if let regex = try? NSRegularExpression(pattern: format.regex) {
                    let range = NSRange(cleanedLine.startIndex..., in: cleanedLine)

                    if let match = regex.firstMatch(in: cleanedLine, range: range),
                       let dateRange = Range(match.range, in: cleanedLine) {

                        let dateString = String(cleanedLine[dateRange])
                        formatter.dateFormat = format.dateFormat

                        if let date = formatter.date(from: dateString) {
                            return date
                        }
                    }
                }
            }
        }

        return nil
    }
}
