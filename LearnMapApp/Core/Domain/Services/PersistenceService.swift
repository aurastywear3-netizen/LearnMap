import Foundation

protocol PersistenceService: Sendable {
    func loadAppData() async throws
    func flushChanges() async throws
}
