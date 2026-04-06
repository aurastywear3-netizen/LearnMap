import Foundation

struct SourceRef: Identifiable, Equatable, Sendable {
    let id: EntityID
    var documentId: EntityID
    var documentType: DocumentType
    var locationType: SourceLocationType
    var locationValue: SourceLocationValue
    var excerpt: String?
    var createdAt: ISODateString
}
