import Foundation

// Day 5 temporary repository: keeps Node and SourceRef in the same in-memory store.
// This is enough to preserve the Document -> SourceRef -> Node boundary
// without pretending that final persistence boundaries are already implemented.
actor NodeRepositoryImpl: NodeRepository {
    private var nodesByID: [EntityID: Node] = [:]
    private var orderedNodeIDs: [EntityID] = []
    private var sourceRefsByID: [EntityID: SourceRef] = [:]
    private var orderedSourceRefIDs: [EntityID] = []

    func fetchNodes(in projectID: EntityID) async throws -> [Node] {
        orderedNodeIDs
            .compactMap { nodesByID[$0] }
            .filter { $0.projectId == projectID }
    }

    func node(withID id: EntityID) async throws -> Node? {
        nodesByID[id]
    }

    func fetchSourceRefs(for documentID: EntityID) async throws -> [SourceRef] {
        orderedSourceRefIDs
            .compactMap { sourceRefsByID[$0] }
            .filter { $0.documentId == documentID }
    }

    func sourceRef(withID id: EntityID) async throws -> SourceRef? {
        sourceRefsByID[id]
    }

    func save(_ sourceRef: SourceRef) async throws {
        if sourceRefsByID[sourceRef.id] == nil {
            orderedSourceRefIDs.append(sourceRef.id)
        }

        sourceRefsByID[sourceRef.id] = sourceRef
    }

    func save(_ node: Node) async throws {
        if nodesByID[node.id] == nil {
            orderedNodeIDs.append(node.id)
        }

        nodesByID[node.id] = node
    }
}
