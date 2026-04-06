import Foundation

struct NodePlacement: Identifiable, Equatable, Sendable {
    let id: EntityID
    var canvasMapId: EntityID
    var nodeId: EntityID
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var isCollapsed: Bool
    var zIndex: Int
    var createdAt: ISODateString
    var updatedAt: ISODateString
}
