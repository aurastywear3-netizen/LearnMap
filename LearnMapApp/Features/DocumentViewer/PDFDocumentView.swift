import SwiftUI
#if canImport(PDFKit) && canImport(UIKit)
import PDFKit
import UIKit
#endif

// Week 1 temporary viewer shell: PDF rendering stays minimal and only needs to support
// open-and-read demo flow without annotations or advanced controls.
struct PDFDocumentView: View {
    let document: PdfDocument
    let loadErrorMessage: String?
    @EnvironmentObject private var environment: AppEnvironment
    @State private var showingExtractSheet = false
    @State private var extractTitle = ""
    @State private var extractContent = ""
    @State private var pageInput = "1"
    @State private var extractionErrorMessage: String?
    @State private var extracting = false

    private var fileURL: URL {
        URL(fileURLWithPath: document.filePath)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button {
                    beginExtraction()
                } label: {
                    Label("Extract Node", systemImage: "plus.square.on.square")
                }

                Spacer()

                if extracting {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            if let loadErrorMessage, loadErrorMessage.isEmpty == false {
                ContentUnavailableView(
                    "PDF Load Failed",
                    systemImage: "exclamationmark.triangle",
                    description: Text(loadErrorMessage)
                )
            } else {
                #if canImport(PDFKit) && canImport(UIKit)
                PDFKitContainerView(fileURL: fileURL)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                #else
                ContentUnavailableView(
                    "PDF Preview Unavailable",
                    systemImage: "doc.richtext",
                    description: Text("This environment cannot render PDFKit. The Week 1 PDF viewer remains a minimal temporary shell.")
                )
                #endif
            }

            metadata
        }
        .padding(24)
        .sheet(isPresented: $showingExtractSheet) {
            NavigationStack {
                Form {
                    Section("Node") {
                        TextField("Title", text: $extractTitle)
                        TextField("Content", text: $extractContent, axis: .vertical)
                            .lineLimit(3...6)
                    }

                    Section("Source") {
                        TextField("Page", text: $pageInput)
                            .keyboardType(.numberPad)
                    }
                }
                .navigationTitle("Extract Node")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingExtractSheet = false
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        Button("Extract") {
                            Task {
                                await extractNode()
                            }
                        }
                    }
                }
                .alert("Extraction Failed", isPresented: extractionErrorBinding) {
                    Button("OK", role: .cancel) {
                        extractionErrorMessage = nil
                    }
                } message: {
                    Text(extractionErrorMessage ?? "")
                }
            }
        }
    }

    private var metadata: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(document.title)
                .font(.headline)
            Text(document.fileName)
                .foregroundStyle(.secondary)
            if let pageCount = document.pageCount {
                Text("\(pageCount) pages")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let loadErrorMessage, loadErrorMessage.isEmpty == false {
                Text(loadErrorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var extractionErrorBinding: Binding<Bool> {
        Binding(
            get: { extractionErrorMessage != nil },
            set: { isPresented in
                if isPresented == false {
                    extractionErrorMessage = nil
                }
            }
        )
    }

    private func beginExtraction() {
        extractTitle = document.title
        extractContent = ""
        pageInput = "1"
        extractionErrorMessage = nil
        showingExtractSheet = true
    }

    @MainActor
    private func extractNode() async {
        extracting = true
        defer { extracting = false }

        do {
            _ = try await environment.extractNodeFromPdfUseCase.execute(
                projectID: document.projectId,
                documentID: document.id,
                input: ExtractNodeFromPdfInput(
                    title: extractTitle,
                    content: extractContent,
                    page: Int(pageInput) ?? 1
                )
            )
            showingExtractSheet = false
        } catch {
            extractionErrorMessage = error.localizedDescription
        }
    }
}

#if canImport(PDFKit) && canImport(UIKit)
private struct PDFKitContainerView: UIViewRepresentable {
    let fileURL: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = PDFDocument(url: fileURL)
    }
}
#endif
