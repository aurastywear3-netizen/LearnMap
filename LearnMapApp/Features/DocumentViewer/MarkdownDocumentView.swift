import SwiftUI

// Week 1 temporary viewer shell: Markdown stays read-only and only renders minimal
// source text needed for open-and-extract flow.
struct MarkdownDocumentView: View {
    let document: MarkdownDocument
    let sourceText: String?
    let loadErrorMessage: String?
    @EnvironmentObject private var environment: AppEnvironment
    @State private var showingExtractSheet = false
    @State private var extractTitle = ""
    @State private var extractContent = ""
    @State private var headingPathInput = ""
    @State private var paragraphIndexInput = "0"
    @State private var extractionErrorMessage: String?
    @State private var extracting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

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
                    "Markdown Load Failed",
                    systemImage: "exclamationmark.triangle",
                    description: Text(loadErrorMessage)
                )
            } else if let sourceText, sourceText.isEmpty == false {
                ScrollView {
                    Text(sourceText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .font(.body.monospaced())
                }
            } else {
                ContentUnavailableView(
                    "Markdown Empty",
                    systemImage: "doc.text",
                    description: Text("No Markdown source text was loaded. The Week 1 Markdown viewer remains a minimal temporary shell.")
                )
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .sheet(isPresented: $showingExtractSheet) {
            NavigationStack {
                Form {
                    Section("Node") {
                        TextField("Title", text: $extractTitle)
                        TextField("Content", text: $extractContent, axis: .vertical)
                            .lineLimit(4...8)
                    }

                    Section("Source") {
                        TextField("Heading Path", text: $headingPathInput)
                        TextField("Paragraph Index", text: $paragraphIndexInput)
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(document.title)
                .font(.headline)
            Text(document.fileName)
                .foregroundStyle(.secondary)
            if let outlineCount = document.outlineTree?.count {
                Text("\(outlineCount) headings")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
        extractContent = sourceText ?? ""
        headingPathInput = (document.outlineTree?.first?.text ?? document.title)
        paragraphIndexInput = "0"
        extractionErrorMessage = nil
        showingExtractSheet = true
    }

    @MainActor
    private func extractNode() async {
        extracting = true
        defer { extracting = false }

        do {
            _ = try await environment.extractNodeFromMarkdownUseCase.execute(
                projectID: document.projectId,
                documentID: document.id,
                input: ExtractNodeFromMarkdownInput(
                    title: extractTitle,
                    content: extractContent,
                    headingPath: parsedHeadingPath,
                    paragraphIndex: Int(paragraphIndexInput) ?? 0
                )
            )
            showingExtractSheet = false
        } catch {
            extractionErrorMessage = error.localizedDescription
        }
    }

    private var parsedHeadingPath: [String] {
        headingPathInput
            .split(separator: ">", omittingEmptySubsequences: true)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
    }
}
