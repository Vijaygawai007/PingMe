//
//  ScanAndUpload_Screen.swift
//  PingMe
//
//  Created by Vijay on 31/12/26.
//

import SwiftUI
import PhotosUI
import Vision
internal import CoreData

struct BillScannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var showCamera = false
    @State private var showPreview = false
    @State private var isProcessing = false
    
    // Extracted & editable fields
    @State private var extractedText = ""
    @State private var title = ""
    @State private var amountText = ""
    @State private var isIncome = false
    @State private var selectedIcon = "doc.text.fill"
    
    private let icons = ["doc.text.fill", "fork.knife", "bag", "car", "house", "cart.fill", "banknote"]
    
    var body: some View {
        NavigationStack {
            Form {
                // 1. Camera / Upload Buttons
                Section("Bill Photo") {
                    HStack(spacing: 12) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Scan Receipt", systemImage: "camera.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("Upload", systemImage: "photo.on.rectangle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 4)
                    
                    if let image = capturedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    if isProcessing {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Reading text from receipt...")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // 2. Transaction Details (Auto-filled from OCR, editable)
                Section("Transaction Details") {
                    TextField("Title (e.g. Grocery, Restaurant)", text: $title)
                    TextField("Amount (₹)", text: $amountText)
                        .keyboardType(.decimalPad)
                    
                    Toggle("Is Income?", isOn: $isIncome)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(icons, id: \.self) { icon in
                                Image(systemName: icon)
                                    .font(.system(size: 18))
                                    .foregroundStyle(selectedIcon == icon ? .white : .primary)
                                    .frame(width: 40, height: 40)
                                    .background(selectedIcon == icon ? Color.color : Color(.secondarySystemFill))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .onTapGesture { selectedIcon = icon }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // 3. Editable Extracted OCR Text Preview
                if !extractedText.isEmpty {
                    Section("Extracted Receipt Text (Editable)") {
                        TextEditor(text: $extractedText)
                            .font(.caption)
                            .frame(minHeight: 120)
                    }
                }
            }
            .navigationTitle("Scan Receipt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Preview") {
                        showPreview = true
                    }
                    .disabled(amountValue <= 0 || title.trimmingCharacters(in: .whitespaces).isEmpty || isProcessing)
                }
            }
            // Open Camera
            .sheet(isPresented: $showCamera) {
                CameraPicker(image: $capturedImage)
                    .ignoresSafeArea()
            }
            // Preview & Verify before saving to Core Data / HistoryList
            .sheet(isPresented: $showPreview) {
                ReceiptPreviewSheet(
                    receiptImage: capturedImage,
                    title: title.trimmingCharacters(in: .whitespaces),
                    amount: amountValue,
                    isIncome: isIncome,
                    icon: selectedIcon,
                    extractedText: extractedText,
                    onEdit: {
                        showPreview = false
                    },
                    onConfirmSave: {
                        saveTransaction()
                    }
                )
            }
            // Handle Gallery Upload
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        capturedImage = uiImage
                    }
                }
            }
            // Run OCR whenever a new photo is captured or uploaded
            .onChange(of: capturedImage) { _, newImage in
                if let newImage {
                    recognizeText(from: newImage)
                }
            }
        }
    }
    
    private var amountValue: Double {
        Double(amountText.replacingOccurrences(of: ",", with: "")) ?? 0
    }
    
    // MARK: - Vision OCR (Image -> Text)
    private func recognizeText(from image: UIImage) {
        guard let cgImage = image.cgImage else { return }
        isProcessing = true
        extractedText = ""
        
        let request = VNRecognizeTextRequest { request, error in
            DispatchQueue.main.async {
                isProcessing = false
                guard error == nil,
                      let observations = request.results as? [VNRecognizedTextObservation] else {
                    return
                }
                
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                extractedText = lines.joined(separator: "\n")
                parseBillDetails(from: lines)
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
    
    // MARK: - Parse the bill details
    private func parseBillDetails(from lines: [String]) {
        if title.isEmpty, let firstLine = lines.first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
            title = firstLine
        }
        
        let numberPattern = #"\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?"#
        guard let regex = try? Regex(numberPattern) else { return }
        var candidateAmounts: [Double] = []
        
        for line in lines {
            let lower = line.lowercased()
            let matches = line.ranges(of: regex).compactMap { Double(line[$0].replacingOccurrences(of: ",", with: "")) }
            if lower.contains("total") || lower.contains("amount") || lower.contains("net"),
               let totalMatch = matches.max() {
                amountText = String(format: "%.0f", totalMatch)
                return
            }
            candidateAmounts.append(contentsOf: matches)
        }
        
        if let maxAmount = candidateAmounts.max() {
            amountText = String(format: "%.0f", maxAmount)
        }
    }
    
    // MARK: - Save to Core Data
    private func saveTransaction() {
        guard !(viewContext.persistentStoreCoordinator?.persistentStores.isEmpty ?? true) else {
            print("ERROR: No persistent store attached to viewContext!")
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let dateString = formatter.string(from: Date())
        
        let entity = TransactionEntity(context: viewContext)
        entity.id = UUID()
        entity.title = title.trimmingCharacters(in: .whitespaces)
        entity.date = dateString
        entity.amount = amountValue
        entity.isIncome = isIncome
        entity.icon = selectedIcon
        entity.billText = extractedText
        entity.createdAt = Date()
        
        do {
            try viewContext.save()
            print("Transaction saved successfully...!")
            showPreview = false
            dismiss()
        } catch let error as NSError {
            print("Core Data save error: \(error), \(error.userInfo)")
        }
    }
    
    // MARK: - Receipt Verification Preview Sheet
    struct ReceiptPreviewSheet: View {
        let receiptImage: UIImage?
        let title: String
        let amount: Double
        let isIncome: Bool
        let icon: String
        let extractedText: String
        let onEdit: () -> Void
        let onConfirmSave: () -> Void
        
        var body: some View {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Transaction summary card (how it will appear in HistoryList)
                        HStack(spacing: 14) {
                            Image(systemName: icon)
                                .font(.system(size: 18))
                                .foregroundStyle(isIncome ? .green : .red)
                                .frame(width: 48, height: 48)
                                .background((isIncome ? Color.green : Color.red).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title)
                                    .font(.headline)
                                Text(isIncome ? "Income" : "Expense")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("\(isIncome ? "+" : "-")₹\(amount, specifier: "%.0f")")
                                .font(.title3.bold())
                                .foregroundStyle(isIncome ? .green : .red)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        
                        // Original Receipt Image
                        if let image = receiptImage {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Receipt Photo")
                                    .font(.subheadline.weight(.semibold))
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: .infinity, maxHeight: 280)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        
                        // Extracted Text Verification
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Extracted Text")
                                .font(.subheadline.weight(.semibold))
                            Text(extractedText.isEmpty ? "No text extracted (manual entry)." : extractedText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }
                .navigationTitle("Confirm Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Edit") { onEdit() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Confirm & Save") {
                            onConfirmSave()
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
        }
    }
    
    // MARK: - UIKit Camera Wrapper
    struct CameraPicker: UIViewControllerRepresentable {
        @Binding var image: UIImage?
        @Environment(\.dismiss) private var dismiss
        
        func makeUIViewController(context: Context) -> UIImagePickerController {
            let picker = UIImagePickerController()
            // Falls back to Photo Library on the Simulator (since Simulator has no camera)
            picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
            picker.delegate = context.coordinator
            return picker
        }
        
        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
        
        func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }
        
        class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
            let parent: CameraPicker
            init(_ parent: CameraPicker) { self.parent = parent }
            
            func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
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
}

#Preview {
    BillScannerSheet()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
