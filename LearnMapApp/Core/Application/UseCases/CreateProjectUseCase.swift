import Foundation

enum CreateProjectUseCaseError: LocalizedError {
    case emptyName

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Project name cannot be empty."
        }
    }
}

struct CreateProjectUseCase {
    private let projectRepository: ProjectRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        name: String,
        description: String?
    ) async throws -> Project {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedName.isEmpty == false else {
            throw CreateProjectUseCaseError.emptyName
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let normalizedDescription = description?.trimmingCharacters(in: .whitespacesAndNewlines)
        let project = Project(
            id: UUID().uuidString,
            name: trimmedName,
            description: normalizedDescription?.isEmpty == true ? nil : normalizedDescription,
            status: .active,
            documentIds: [],
            nodeIds: [],
            canvasMapIds: [],
            createdAt: now,
            updatedAt: now
        )

        try await projectRepository.save(project)
        store.upsertProject(project)
        store.selectProject(project.id)

        return project
    }
}
