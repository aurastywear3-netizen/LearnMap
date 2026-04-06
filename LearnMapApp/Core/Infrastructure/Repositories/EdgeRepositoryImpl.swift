import Foundation

// Day 7 temporary repository: in-memory only.
// This keeps Edge separate from NodePlacement while avoiding a premature persistence split.
actor EdgeRepositoryImpl: EdgeRepository {
    private var edgesByID: [EntityID: Edge] = [:]
    private var orderedEdgeIDs: [EntityID] = []

    func fetchEdges(in canvasMapID: EntityID) async throws -> [Edge] {
        orderedEdgeIDs
            .compactMap { edgesByID[$0] }
            .filter { $0.canvasMapId == canvasMapID }
    }

    func edge(withID id: EntityID) async throws -> Edge? {
        edgesByID[id]
    }

    func save(_ edge: Edge) async throws {
        if edgesByID[edge.id] == nil {
            orderedEdgeIDs.append(edge.id)
        }

        edgesByID[edge.id] = edge
    }
}
