import XCTest
@testable import LearnMapApp

@MainActor
final class ExtractNodeFromMarkdownUseCaseTests: XCTestCase {
    func testExtractNodeCreatesSourceRefAndUpdatesProjectAndStore() async throws {
        let store = AppStore()
        let projectRepository = ProjectRepositoryImpl()
        let documentRepository = DocumentRepositoryImpl()
        let nodeRepository = NodeRepositoryImpl()
        let useCase = ExtractNodeFromMarkdownUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            nodeRepository: nodeRepository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )
        let project = Project(
            id: "project-1",
            name: "Reading",
            description: nil,
            status: .active,
            documentIds: ["document-1"],
            nodeIds: [],
            canvasMapIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let document = MarkdownDocument(
            id: "document-1",
            projectId: project.id,
            title: "Heading",
            fileName: "notes.md",
            filePath: "/tmp/notes.md",
            status: .readable,
            fileSize: nil,
            mimeType: "text/markdown",
            outlineTree: nil,
            parsedBlocks: nil,
            annotationIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )

        try await projectRepository.save(project)
        try await documentRepository.save(.markdown(document))
        store.upsertProject(project)
        store.upsertDocument(.markdown(document))

        let node = try await useCase.execute(
            projectID: project.id,
            documentID: document.id,
            input: ExtractNodeFromMarkdownInput(
                title: "Key idea",
                content: "Important summary",
                headingPath: ["Heading"],
                paragraphIndex: 0
            )
        )

        let fetchedNode = try await nodeRepository.node(withID: node.id)
        let updatedProject = try await projectRepository.project(withID: project.id)
        let storedNodes = store.nodes(for: project.id)
        let sourceRef = try await nodeRepository.sourceRef(withID: node.sourceRefIds[0])

        XCTAssertEqual(fetchedNode?.title, "Key idea")
        XCTAssertEqual(sourceRef?.documentId, document.id)
        XCTAssertEqual(sourceRef?.documentType, .markdown)
        XCTAssertEqual(updatedProject?.nodeIds, [node.id])
        XCTAssertEqual(storedNodes.count, 1)
        XCTAssertEqual(storedNodes.first?.createdFrom, .markdown)
        XCTAssertEqual(storedNodes.first?.status, .extracted)
    }
}
