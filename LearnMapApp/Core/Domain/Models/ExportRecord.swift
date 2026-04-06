import Foundation

struct ExportRecord: Identifiable, Equatable, Sendable {
    let id: EntityID
    var projectId: EntityID
    var canvasMapId: EntityID?
    var nodeIds: [EntityID]?
    var format: ExportFormat
    var contentPreview: String?
    var createdAt: ISODateString
}
