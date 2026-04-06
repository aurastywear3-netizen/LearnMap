import Foundation

enum CreateCanvasUseCaseError: LocalizedError {
    case projectNotFound

    var errorDescription: String? {
        switch self {
        case .projectNotFound:
            return "The current project could not be found."
        }
    }
}

struct CreateCanvasUseCase {
    private let projectRepository: ProjectRepository
    private let canvasMapRepository: CanvasMapRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        canvasMapRepository: CanvasMapRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.canvasMapRepository = canvasMapRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        projectID: EntityID,
        title: String?
    ) async throws -> CanvasMap {
        guard var project = try await projectRepository.project(withID: projectID) else {
            throw CreateCanvasUseCaseError.projectNotFound
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let trimmedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        let canvasTitle = (trimmedTitle?.isEmpty == false)
            ? trimmedTitle!
            : "Canvas \(project.canvasMapIds.count + 1)"
        let canvasMap = CanvasMap(
            id: UUID().uuidString,
            projectId: projectID,
            title: canvasTitle,
            status: .created,
            width: 2400,
            height: 1600,
            backgroundType: .plain,
            nodePlacementIds: [],
            edgeIds: [],
            createdAt: now,
            updatedAt: now
        )

        try await canvasMapRepository.save(canvasMap)

        if project.canvasMapIds.contains(canvasMap.id) == false {
            project.canvasMapIds.append(canvasMap.id)
        }
        project.updatedAt = now

        try await projectRepository.save(project)
        store.upsertCanvasMap(canvasMap)
        store.upsertProject(project)
        store.openCanvasEditor(canvasMap.id)

        return canvasMap
    }
}
