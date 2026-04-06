import Foundation

enum CreateEdgeUseCaseError: LocalizedError {
    case projectNotFound
    case canvasNotFound
    case fromPlacementNotFound
    case toPlacementNotFound
    case placementCanvasMismatch
    case samePlacement

    var errorDescription: String? {
        switch self {
        case .projectNotFound:
            return "The current project could not be found."
        case .canvasNotFound:
            return "The selected canvas could not be found."
        case .fromPlacementNotFound:
            return "The starting node placement could not be found."
        case .toPlacementNotFound:
            return "The ending node placement could not be found."
        case .placementCanvasMismatch:
            return "Both node placements must belong to the selected canvas."
        case .samePlacement:
            return "A node placement cannot connect to itself."
        }
    }
}

struct CreateEdgeUseCase {
    private let projectRepository: ProjectRepository
    private let canvasMapRepository: CanvasMapRepository
    private let edgeRepository: EdgeRepository
    private let store: AppStore
    private let nowProvider: () -> Date

    init(
        projectRepository: ProjectRepository,
        canvasMapRepository: CanvasMapRepository,
        edgeRepository: EdgeRepository,
        store: AppStore,
        nowProvider: @escaping () -> Date = Date.init
    ) {
        self.projectRepository = projectRepository
        self.canvasMapRepository = canvasMapRepository
        self.edgeRepository = edgeRepository
        self.store = store
        self.nowProvider = nowProvider
    }

    func execute(
        projectID: EntityID,
        canvasMapID: EntityID,
        fromNodePlacementID: EntityID,
        toNodePlacementID: EntityID
    ) async throws -> Edge {
        guard fromNodePlacementID != toNodePlacementID else {
            throw CreateEdgeUseCaseError.samePlacement
        }

        guard var project = try await projectRepository.project(withID: projectID) else {
            throw CreateEdgeUseCaseError.projectNotFound
        }
        guard var canvasMap = try await canvasMapRepository.canvasMap(withID: canvasMapID) else {
            throw CreateEdgeUseCaseError.canvasNotFound
        }
        guard canvasMap.projectId == projectID else {
            throw CreateEdgeUseCaseError.canvasNotFound
        }
        guard let fromPlacement = try await canvasMapRepository.nodePlacement(withID: fromNodePlacementID) else {
            throw CreateEdgeUseCaseError.fromPlacementNotFound
        }
        guard let toPlacement = try await canvasMapRepository.nodePlacement(withID: toNodePlacementID) else {
            throw CreateEdgeUseCaseError.toPlacementNotFound
        }
        guard fromPlacement.canvasMapId == canvasMapID, toPlacement.canvasMapId == canvasMapID else {
            throw CreateEdgeUseCaseError.placementCanvasMismatch
        }

        let existingEdges = try await edgeRepository.fetchEdges(in: canvasMapID)
        if let existingEdge = existingEdges.first(where: {
            $0.fromNodePlacementId == fromNodePlacementID && $0.toNodePlacementId == toNodePlacementID
        }) {
            store.openCanvasEditor(canvasMapID)
            return existingEdge
        }

        let now = ISO8601DateFormatter().string(from: nowProvider())
        let edge = Edge(
            id: UUID().uuidString,
            canvasMapId: canvasMapID,
            fromNodePlacementId: fromNodePlacementID,
            toNodePlacementId: toNodePlacementID,
            relationType: .generic,
            label: nil,
            createdAt: now,
            updatedAt: now
        )

        try await edgeRepository.save(edge)

        canvasMap.edgeIds.append(edge.id)
        if canvasMap.status == .collecting {
            canvasMap.status = .organizing
        }
        canvasMap.updatedAt = now
        try await canvasMapRepository.save(canvasMap)

        project.updatedAt = now
        try await projectRepository.save(project)

        store.upsertEdge(edge)
        store.upsertCanvasMap(canvasMap)
        store.upsertProject(project)
        store.openCanvasEditor(canvasMapID)

        return edge
    }
}
