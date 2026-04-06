import Foundation
import XCTest
@testable import LearnMapApp

@MainActor
final class ImportMarkdownUseCaseTests: XCTestCase {
    func testImportMarkdownAddsDocumentToProjectRepositoryAndStore() async throws {
        let store = AppStore()
        let projectRepository = ProjectRepositoryImpl()
        let fileManager = FileManager.default
        let importsRoot = fileManager.temporaryDirectory.appendingPathComponent(
            UUID().uuidString,
            isDirectory: true
        )
        let documentRepository = DocumentRepositoryImpl(
            fileManager: fileManager,
            importsDirectoryURLProvider: { importsRoot }
        )
        let useCase = ImportMarkdownUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            parser: MarkdownParser(),
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )
        let project = Project(
            id: "project-1",
            name: "Day 3 Project",
            description: nil,
            status: .active,
            documentIds: [],
            nodeIds: [],
            canvasMapIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let sourceURL = fileManager.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).md")

        try "# Heading\n\nParagraph".write(to: sourceURL, atomically: true, encoding: .utf8)
        try await projectRepository.save(project)
        store.upsertProject(project)

        defer {
            try? fileManager.removeItem(at: sourceURL)
            try? fileManager.removeItem(at: importsRoot)
        }

        let document = try await useCase.execute(
            projectID: project.id,
            sourceURL: sourceURL
        )

        let repositoryDocuments = try await documentRepository.fetchDocuments(in: project.id)
        let updatedProject = try await projectRepository.project(withID: project.id)
        let storedDocuments = store.documents(for: project.id)

        XCTAssertEqual(document.type, .markdown)
        XCTAssertEqual(repositoryDocuments.count, 1)
        XCTAssertEqual(repositoryDocuments.first?.id, document.id)
        XCTAssertEqual(updatedProject?.documentIds, [document.id])
        XCTAssertEqual(storedDocuments.count, 1)
        XCTAssertEqual(storedDocuments.first?.id, document.id)
        XCTAssertEqual(document.markdown?.title, "Heading")
    }
}
