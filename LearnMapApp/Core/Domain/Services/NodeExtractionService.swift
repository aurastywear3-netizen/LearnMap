import Foundation

protocol NodeExtractionService: Sendable {
    func makeNode(
        title: String,
        content: String?,
        createdFrom: NodeCreatedFrom,
        projectID: EntityID,
        sourceRefs: [SourceRef]
    ) throws -> Node
}
