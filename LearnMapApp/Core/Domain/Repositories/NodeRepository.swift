import Foundation

protocol NodeRepository: Sendable {
    func fetchNodes(in projectID: EntityID) async throws -> [Node]
    func node(withID id: EntityID) async throws -> Node?
    func fetchSourceRefs(for documentID: EntityID) async throws -> [SourceRef]
    func sourceRef(withID id: EntityID) async throws -> SourceRef?
    func save(_ sourceRef: SourceRef) async throws
    func save(_ node: Node) async throws
}
