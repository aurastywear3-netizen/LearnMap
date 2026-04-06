import Foundation

struct Edge: Identifiable, Equatable, Sendable {
    let id: EntityID
    var canvasMapId: EntityID
    var fromNodePlacementId: EntityID
    var toNodePlacementId: EntityID
    var relationType: EdgeRelationType
    var label: String?
    var createdAt: ISODateString
    var updatedAt: ISODateString
}
