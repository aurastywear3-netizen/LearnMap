import Foundation

// Day 2 temporary repository: in-memory only.
// This keeps the project creation flow inside the correct layers
// without pretending that full persistence is already implemented.
actor ProjectRepositoryImpl: ProjectRepository {
    private var projectsByID: [EntityID: Project] = [:]
    private var orderedIDs: [EntityID] = []

    func fetchProjects() async throws -> [Project] {
        orderedIDs.compactMap { projectsByID[$0] }
    }

    func project(withID id: EntityID) async throws -> Project? {
        projectsByID[id]
    }

    func save(_ project: Project) async throws {
        if projectsByID[project.id] == nil {
            orderedIDs.append(project.id)
        }

        projectsByID[project.id] = project
    }
}
