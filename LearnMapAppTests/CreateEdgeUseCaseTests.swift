import XCTest
@testable import LearnMapApp

@MainActor
final class CreateEdgeUseCaseTests: XCTestCase {
    func testCreateEdgeCreatesGenericEdgeAndUpdatesCanvasAndStore() async throws {
        let store = AppStore()
        let projectRepository = ProjectRepositoryImpl()
        let canvasMapRepository = CanvasMapRepositoryImpl()
        let edgeRepository = EdgeRepositoryImpl()
        let useCase = CreateEdgeUseCase(
            projectRepository: projectRepository,
            canvasMapRepository: canvasMapRepository,
            edgeRepository: edgeRepository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )
        let project = Project(
            id: "project-1",
            name: "Canvas Project",
            description: nil,
            status: .active,
            documentIds: [],
            nodeIds: [],
            canvasMapIds: ["canvas-1"],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let canvasMap = CanvasMap(
            id: "canvas-1",
            projectId: project.id,
            title: "Canvas 1",
            status: .collecting,
            width: 2400,
            height: 1600,
            backgroundType: .plain,
            nodePlacementIds: ["placement-1", "placement-2"],
            edgeIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let fromPlacement = NodePlacement(
            id: "placement-1",
            canvasMapId: canvasMap.id,
            nodeId: "node-1",
            x: 80,
            y: 80,
            width: 220,
            height: 120,
            isCollapsed: false,
            zIndex: 0,
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let toPlacement = NodePlacement(
            id: "placement-2",
            canvasMapId: canvasMap.id,
            nodeId: "node-2",
            x: 340,
            y: 80,
            width: 220,
            height: 120,
            isCollapsed: false,
            zIndex: 1,
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )

        try await projectRepository.save(project)
        try await canvasMapRepository.save(canvasMap)
        try await canvasMapRepository.save(fromPlacement)
        try await canvasMapRepository.save(toPlacement)
        store.upsertProject(project)
        store.upsertCanvasMap(canvasMap)
        store.upsertNodePlacement(fromPlacement)
        store.upsertNodePlacement(toPlacement)

        let edge = try await useCase.execute(
            projectID: project.id,
            canvasMapID: canvasMap.id,
            fromNodePlacementID: fromPlacement.id,
            toNodePlacementID: toPlacement.id
        )

        let updatedCanvasMap = try await canvasMapRepository.canvasMap(withID: canvasMap.id)
        let storedEdges = store.edges(for: canvasMap.id)

        XCTAssertEqual(edge.relationType, .generic)
        XCTAssertEqual(updatedCanvasMap?.edgeIds, [edge.id])
        XCTAssertEqual(updatedCanvasMap?.status, .organizing)
        XCTAssertEqual(storedEdges.count, 1)
        XCTAssertEqual(storedEdges.first?.fromNodePlacementId, fromPlacement.id)
        XCTAssertEqual(store.currentCanvasMap?.id, canvasMap.id)
    }
}
