import Foundation

struct ImportMarkdownUseCase {
    private let projectRepository: ProjectRepository
    private let documentRepository: DocumentRepository
    private let parser: DocumentParser
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        documentRepository: DocumentRepository,
        parser: DocumentParser,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.documentRepository = documentRepository
        self.parser = parser
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        projectID: EntityID,
        sourceURL: URL
    ) async throws -> Document {
        guard var project = try await projectRepository.project(withID: projectID) else {
            throw ImportDocumentUseCaseError.projectNotFound
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let documentID = UUID().uuidString
        let storedFileURL = try await documentRepository.storeImportedFile(
            from: sourceURL,
            as: documentID,
            preferredPathExtension: sourceURL.pathExtension.isEmpty ? "md" : sourceURL.pathExtension
        )
        let document = try await parser.prepareDocument(
            id: documentID,
            from: storedFileURL,
            projectID: projectID,
            createdAt: now
        )

        try await documentRepository.save(document)

        if project.documentIds.contains(document.id) == false {
            project.documentIds.append(document.id)
        }
        project.updatedAt = now

        try await projectRepository.save(project)
        store.upsertDocument(document)
        store.upsertProject(project)

        return document
    }
}
