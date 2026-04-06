import Foundation

enum AddNodeToCanvasUseCaseError: LocalizedError {
    case projectNotFound
    case canvasNotFound
    case nodeNotFound
    case crossProjectMismatch

    var errorDescription: String? {
        switch self {
        case .projectNotFound:
            return "The current project could not be found."
        case .canvasNotFound:
            return "The selected canvas could not be found."
        case .nodeNotFound:
            return "The selected node could not be found."
        case .crossProjectMismatch:
            return "The node and canvas must belong to the same project."
        }
    }
}

struct AddNodeToCanvasUseCase {
    private let projectRepository: ProjectRepository
    private let nodeRepository: NodeRepository
    private let canvasMapRepository: CanvasMapRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        nodeRepository: NodeRepository,
        canvasMapRepository: CanvasMapRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.nodeRepository = nodeRepository
        self.canvasMapRepository = canvasMapRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        projectID: EntityID,
        canvasMapID: EntityID,
        nodeID: EntityID
    ) async throws -> NodePlacement {
        guard var project = try await projectRepository.project(withID: projectID) else {
            throw AddNodeToCanvasUseCaseError.projectNotFound
        }
        guard var canvasMap = try await canvasMapRepository.canvasMap(withID: canvasMapID) else {
            throw AddNodeToCanvasUseCaseError.canvasNotFound
        }
        guard let node = try await nodeRepository.node(withID: nodeID) else {
            throw AddNodeToCanvasUseCaseError.nodeNotFound
        }
        guard canvasMap.projectId == projectID, node.projectId == projectID else {
            throw AddNodeToCanvasUseCaseError.crossProjectMismatch
        }

        let existingPlacements = try await canvasMapRepository.fetchNodePlacements(in: canvasMapID)
        if let existingPlacement = existingPlacements.first(where: { $0.nodeId == nodeID }) {
            store.openCanvasEditor(canvasMapID)
            return existingPlacement
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let placementIndex = existingPlacements.count
        let nodePlacement = NodePlacement(
            id: UUID().uuidString,
            canvasMapId: canvasMapID,
            nodeId: nodeID,
            x: 80 + Double(placementIndex % 4) * 260,
            y: 80 + Double(placementIndex / 4) * 180,
            width: 220,
            height: 120,
            isCollapsed: false,
            zIndex: placementIndex,
            createdAt: now,
            updatedAt: now
        )

        try await canvasMapRepository.save(nodePlacement)

        canvasMap.nodePlacementIds.append(nodePlacement.id)
        if canvasMap.status == .created {
            canvasMap.status = .collecting
        }
        canvasMap.updatedAt = now
        try await canvasMapRepository.save(canvasMap)

        let updatedNode = node.status == .placed ? node : node.withStatus(.placed, updatedAt: now)
        try await nodeRepository.save(updatedNode)

        project.updatedAt = now
        try await projectRepository.save(project)

        store.upsertNodePlacement(nodePlacement)
        store.upsertCanvasMap(canvasMap)
        store.upsertNode(updatedNode)
        store.upsertProject(project)
        store.openCanvasEditor(canvasMapID)

        return nodePlacement
    }
}
