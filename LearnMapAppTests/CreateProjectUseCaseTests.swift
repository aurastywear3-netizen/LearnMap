import XCTest
@testable import LearnMapApp

@MainActor
final class CreateProjectUseCaseTests: XCTestCase {
    func testCreateProjectAddsProjectToRepositoryAndStore() async throws {
        let store = AppStore()
        let repository = ProjectRepositoryImpl()
        let useCase = CreateProjectUseCase(
            projectRepository: repository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )

        let project = try await useCase.execute(
            name: "IELTS Reading",
            description: "Week 2 prep"
        )

        let repositoryProjects = try await repository.fetchProjects()

        XCTAssertEqual(project.name, "IELTS Reading")
        XCTAssertEqual(project.status, .active)
        XCTAssertEqual(store.allProjects.count, 1)
        XCTAssertEqual(store.currentProject?.id, project.id)
        XCTAssertEqual(repositoryProjects.count, 1)
        XCTAssertEqual(repositoryProjects.first?.id, project.id)
    }
}
