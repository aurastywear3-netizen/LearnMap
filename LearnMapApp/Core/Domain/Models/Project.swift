import Foundation

struct Project: Identifiable, Equatable, Sendable {
    let id: EntityID
    var name: String
    var description: String?
    var status: ProjectStatus
    var documentIds: [EntityID]
    var nodeIds: [EntityID]
    var canvasMapIds: [EntityID]
    var createdAt: ISODateString
    var updatedAt: ISODateString
}
