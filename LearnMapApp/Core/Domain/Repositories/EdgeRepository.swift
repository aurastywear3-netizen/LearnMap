import Foundation

protocol EdgeRepository: Sendable {
    func fetchEdges(in canvasMapID: EntityID) async throws -> [Edge]
    func edge(withID id: EntityID) async throws -> Edge?
    func save(_ edge: Edge) async throws
}
