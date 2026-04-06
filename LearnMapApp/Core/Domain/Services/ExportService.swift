import Foundation

protocol ExportService: Sendable {
    func makeExportRecord(
        projectID: EntityID,
        canvasMapID: EntityID?,
        nodeIDs: [EntityID]?,
        format: ExportFormat
    ) throws -> ExportRecord
}
