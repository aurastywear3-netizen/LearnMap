import Foundation

protocol DocumentRepository: Sendable {
    func fetchDocuments(in projectID: EntityID) async throws -> [Document]
    func document(withID id: EntityID) async throws -> Document?
    func loadMarkdownText(for documentID: EntityID) async throws -> String
    func storeImportedFile(
        from sourceURL: URL,
        as documentID: EntityID,
        preferredPathExtension: String?
    ) async throws -> URL
    func save(_ document: Document) async throws
}
