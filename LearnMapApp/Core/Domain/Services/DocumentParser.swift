import Foundation

protocol DocumentParser: Sendable {
    func prepareDocument(
        id: EntityID,
        from sourceURL: URL,
        projectID: EntityID,
        createdAt: ISODateString
    ) async throws -> Document
}
