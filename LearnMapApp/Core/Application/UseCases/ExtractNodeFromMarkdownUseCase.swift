import Foundation

struct ExtractNodeFromMarkdownInput {
    var title: String
    var content: String?
    var headingPath: [String]
    var paragraphIndex: Int
}

struct ExtractNodeFromMarkdownUseCase {
    private let projectRepository: ProjectRepository
    private let documentRepository: DocumentRepository
    private let nodeRepository: NodeRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        documentRepository: DocumentRepository,
        nodeRepository: NodeRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.documentRepository = documentRepository
        self.nodeRepository = nodeRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        projectID: EntityID,
        documentID: EntityID,
        input: ExtractNodeFromMarkdownInput
    ) async throws -> Node {
        let trimmedTitle = input.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedTitle.isEmpty == false else {
            throw ExtractNodeUseCaseError.emptyTitle
        }

        guard var project = try await projectRepository.project(withID: projectID) else {
            throw ExtractNodeUseCaseError.projectNotFound
        }

        guard let document = try await documentRepository.document(withID: documentID) else {
            throw ExtractNodeUseCaseError.documentNotFound
        }

        guard let markdownDocument = document.markdown else {
            throw ExtractNodeUseCaseError.wrongDocumentType
        }

        let normalizedContent = normalize(input.content)
        let headingPath = input.headingPath.isEmpty ? [markdownDocument.title] : input.headingPath
        let now = ISO8601DateFormatter().string(from: nowProvider())
        let sourceRef = SourceRef(
            id: UUID().uuidString,
            documentId: documentID,
            documentType: .markdown,
            locationType: .mdParagraph,
            locationValue: .mdParagraph(
                MdParagraphLocationValue(
                    headingPath: headingPath,
                    paragraphIndex: max(0, input.paragraphIndex)
                )
            ),
            excerpt: normalizedContent ?? trimmedTitle,
            createdAt: now
        )
        let node = Node(
            id: UUID().uuidString,
            projectId: projectID,
            title: trimmedTitle,
            content: normalizedContent,
            nodeType: .free,
            createdFrom: .markdown,
            sourceRefIds: [sourceRef.id],
            status: .extracted,
            tags: nil,
            createdAt: now,
            updatedAt: now
        )

        try await nodeRepository.save(sourceRef)
        try await nodeRepository.save(node)

        if project.nodeIds.contains(node.id) == false {
            project.nodeIds.append(node.id)
        }
        project.updatedAt = now

        try await projectRepository.save(project)
        store.upsertSourceRef(sourceRef)
        store.upsertNode(node)
        store.upsertProject(project)

        return node
    }

    private func normalize(_ content: String?) -> String? {
        guard let content else {
            return nil
        }

        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
