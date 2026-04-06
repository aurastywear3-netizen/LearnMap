import Foundation

struct Annotation: Identifiable, Equatable, Sendable {
    let id: EntityID
    var documentId: EntityID
    var page: Int
    var annotationType: AnnotationType
    var payload: AnnotationPayload
    var color: String?
    var createdAt: ISODateString
    var updatedAt: ISODateString
}
