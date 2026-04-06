import Foundation

protocol ProjectRepository: Sendable {
    func fetchProjects() async throws -> [Project]
    func project(withID id: EntityID) async throws -> Project?
    func save(_ project: Project) async throws
}
