import Foundation

protocol CanvasMapRepository: Sendable {
    func fetchCanvasMaps(in projectID: EntityID) async throws -> [CanvasMap]
    func canvasMap(withID id: EntityID) async throws -> CanvasMap?
    func fetchNodePlacements(in canvasMapID: EntityID) async throws -> [NodePlacement]
    func nodePlacement(withID id: EntityID) async throws -> NodePlacement?
    func save(_ nodePlacement: NodePlacement) async throws
    func save(_ canvasMap: CanvasMap) async throws
}
