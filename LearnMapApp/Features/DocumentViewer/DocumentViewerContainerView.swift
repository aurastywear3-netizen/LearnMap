import SwiftUI

struct DocumentViewerContainerView: View {
    let project: Project
    let document: Document
    @EnvironmentObject private var store: AppStore

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    store.closeDocumentViewer()
                } label: {
                    Label("Back to Project", systemImage: "chevron.left")
                }

                Spacer()

                Text(project.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(document.type.rawValue.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)

            Divider()

            Group {
                switch document {
                case .pdf(let pdfDocument):
                    PDFDocumentView(
                        document: pdfDocument,
                        loadErrorMessage: store.ui.documentViewer.loadErrorMessage
                    )
                case .markdown(let markdownDocument):
                    MarkdownDocumentView(
                        document: markdownDocument,
                        sourceText: store.ui.documentViewer.markdownSourceText,
                        loadErrorMessage: store.ui.documentViewer.loadErrorMessage
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
