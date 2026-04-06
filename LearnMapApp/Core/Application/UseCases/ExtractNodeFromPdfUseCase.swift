import Foundation

enum ExtractNodeUseCaseError: LocalizedError {
    case emptyTitle
    case projectNotFound
    case documentNotFound
    case wrongDocumentType

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Node title cannot be empty."
        case .projectNotFound:
            return "The current project could not be found."
        case .documentNotFound:
            return "The selected document could not be found."
        case .wrongDocumentType:
            return "The selected document type does not match this extraction flow."
        }
    }
}

struct ExtractNodeFromPdfInput {
    var title: String
    var content: String?
    var page: Int
}

struct ExtractNodeFromPdfUseCase {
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
        input: ExtractNodeFromPdfInput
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

        guard document.pdf != nil else {
            throw ExtractNodeUseCaseError.wrongDocumentType
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let normalizedContent = normalize(input.content)
        let sourceRef = SourceRef(
            id: UUID().uuidString,
            documentId: documentID,
            documentType: .pdf,
            locationType: .pdfPage,
            locationValue: .pdfPage(
                PdfPageLocationValue(page: max(1, input.page))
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
            createdFrom: .pdf,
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
