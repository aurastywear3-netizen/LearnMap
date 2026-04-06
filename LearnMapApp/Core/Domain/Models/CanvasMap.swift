import Foundation

struct CanvasMap: Identifiable, Equatable, Sendable {
    let id: EntityID
    var projectId: EntityID
    var title: String
    var status: CanvasMapStatus
    var width: Double
    var height: Double
    var backgroundType: BackgroundType?
    var nodePlacementIds: [EntityID]
    var edgeIds: [EntityID]
    var createdAt: ISODateString
    var updatedAt: ISODateString
}
