import Foundation

// Day 6 temporary repository: keeps CanvasMap and NodePlacement in the same in-memory store.
// This is enough to validate the Node -> CanvasMap / NodePlacement boundary
// without pretending that final persistence partitions are already implemented.
actor CanvasMapRepositoryImpl: CanvasMapRepository {
    private var canvasMapsByID: [EntityID: CanvasMap] = [:]
    private var orderedCanvasMapIDs: [EntityID] = []
    private var nodePlacementsByID: [EntityID: NodePlacement] = [:]
    private var orderedNodePlacementIDs: [EntityID] = []

    func fetchCanvasMaps(in projectID: EntityID) async throws -> [CanvasMap] {
        orderedCanvasMapIDs
            .compactMap { canvasMapsByID[$0] }
            .filter { $0.projectId == projectID }
    }

    func canvasMap(withID id: EntityID) async throws -> CanvasMap? {
        canvasMapsByID[id]
    }

    func fetchNodePlacements(in canvasMapID: EntityID) async throws -> [NodePlacement] {
        orderedNodePlacementIDs
            .compactMap { nodePlacementsByID[$0] }
            .filter { $0.canvasMapId == canvasMapID }
    }

    func nodePlacement(withID id: EntityID) async throws -> NodePlacement? {
        nodePlacementsByID[id]
    }

    func save(_ nodePlacement: NodePlacement) async throws {
        if nodePlacementsByID[nodePlacement.id] == nil {
            orderedNodePlacementIDs.append(nodePlacement.id)
        }

        nodePlacementsByID[nodePlacement.id] = nodePlacement
    }

    func save(_ canvasMap: CanvasMap) async throws {
        if canvasMapsByID[canvasMap.id] == nil {
            orderedCanvasMapIDs.append(canvasMap.id)
        }

        canvasMapsByID[canvasMap.id] = canvasMap
    }
}
