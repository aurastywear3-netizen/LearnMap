import Foundation
import XCTest
@testable import LearnMapApp

@MainActor
final class OpenDocumentUseCaseTests: XCTestCase {
    func testOpenMarkdownDocumentLoadsSourceAndSwitchesViewerMode() async throws {
        let store = AppStore()
        let fileManager = FileManager.default
        let repository = DocumentRepositoryImpl()
        let sourceURL = fileManager.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).md")
        let document = MarkdownDocument(
            id: "markdown-1",
            projectId: "project-1",
            title: "Heading",
            fileName: "notes.md",
            filePath: sourceURL.path,
            status: .imported,
            fileSize: nil,
            mimeType: "text/markdown",
            outlineTree: nil,
            parsedBlocks: nil,
            annotationIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let useCase = OpenDocumentUseCase(
            documentRepository: repository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )

        try "# Heading\n\nParagraph".write(to: sourceURL, atomically: true, encoding: .utf8)
        try await repository.save(.markdown(document))

        defer {
            try? fileManager.removeItem(at: sourceURL)
        }

        try await useCase.execute(documentID: document.id)

        XCTAssertEqual(store.currentDocument?.id, document.id)
        XCTAssertEqual(store.ui.documentViewer.mode, .markdown)
        XCTAssertEqual(store.ui.documentViewer.markdownSourceText, "# Heading\n\nParagraph")
        XCTAssertEqual(store.currentDocument?.status, .readable)
    }

    func testOpenPdfDocumentSwitchesViewerMode() async throws {
        let store = AppStore()
        let fileManager = FileManager.default
        let repository = DocumentRepositoryImpl()
        let sourceURL = fileManager.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).pdf")
        let document = PdfDocument(
            id: "pdf-1",
            projectId: "project-1",
            title: "Reader",
            fileName: "reader.pdf",
            filePath: sourceURL.path,
            status: .imported,
            fileSize: nil,
            mimeType: "application/pdf",
            pageCount: 8,
            annotationIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let useCase = OpenDocumentUseCase(
            documentRepository: repository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )

        try Data("%PDF-1.4".utf8).write(to: sourceURL)
        try await repository.save(.pdf(document))

        defer {
            try? fileManager.removeItem(at: sourceURL)
        }

        try await useCase.execute(documentID: document.id)

        XCTAssertEqual(store.currentDocument?.id, document.id)
        XCTAssertEqual(store.ui.documentViewer.mode, .pdf)
        XCTAssertNil(store.ui.documentViewer.markdownSourceText)
        XCTAssertEqual(store.currentDocument?.status, .readable)
    }
}
