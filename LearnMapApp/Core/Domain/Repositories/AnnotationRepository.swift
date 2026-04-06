import Foundation

protocol AnnotationRepository: Sendable {
    func fetchAnnotations(for documentID: EntityID) async throws -> [Annotation]
    func annotation(withID id: EntityID) async throws -> Annotation?
    func save(_ annotation: Annotation) async throws
}
