import Foundation

enum OpenDocumentUseCaseError: LocalizedError {
    case documentNotFound

    var errorDescription: String? {
        switch self {
        case .documentNotFound:
            return "The selected document could not be found."
        }
    }
}

struct OpenDocumentUseCase {
    private let documentRepository: DocumentRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        documentRepository: DocumentRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.documentRepository = documentRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(documentID: EntityID) async throws {
        guard let existingDocument = try await documentRepository.document(withID: documentID) else {
            throw OpenDocumentUseCaseError.documentNotFound
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        var markdownSourceText: String?
        var loadErrorMessage: String?
        var openedDocument = existingDocument

        switch existingDocument {
        case .pdf(let pdfDocument):
            if FileManager.default.fileExists(atPath: pdfDocument.filePath) {
                openedDocument = existingDocument.withStatus(.readable, updatedAt: now)
            } else {
                loadErrorMessage = "The PDF file could not be found at the stored path."
            }
        case .markdown:
            do {
                markdownSourceText = try await documentRepository.loadMarkdownText(for: documentID)
                openedDocument = existingDocument.withStatus(.readable, updatedAt: now)
            } catch {
                loadErrorMessage = error.localizedDescription
            }
        }

        try await documentRepository.save(openedDocument)
        store.upsertDocument(openedDocument)
        store.openDocumentViewer(
            document: openedDocument,
            markdownSourceText: markdownSourceText,
            loadErrorMessage: loadErrorMessage
        )
    }
}
