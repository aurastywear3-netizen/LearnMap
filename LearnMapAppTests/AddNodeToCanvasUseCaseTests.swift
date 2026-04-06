import XCTest
@testable import LearnMapApp

@MainActor
final class AddNodeToCanvasUseCaseTests: XCTestCase {
    func testAddNodeToCanvasCreatesPlacementAndUpdatesStore() async throws {
        let store = AppStore()
        let projectRepository = ProjectRepositoryImpl()
        let nodeRepository = NodeRepositoryImpl()
        let canvasMapRepository = CanvasMapRepositoryImpl()
        let useCase = AddNodeToCanvasUseCase(
            projectRepository: projectRepository,
            nodeRepository: nodeRepository,
            canvasMapRepository: canvasMapRepository,
            store: store,
            nowProvider: { Date(timeIntervalSince1970: 1_775_433_600) }
        )
        let project = Project(
            id: "project-1",
            name: "Canvas Project",
            description: nil,
            status: .active,
            documentIds: [],
            nodeIds: ["node-1"],
            canvasMapIds: ["canvas-1"],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let node = Node(
            id: "node-1",
            projectId: project.id,
            title: "Concept",
            content: "summary",
            nodeType: .free,
            createdFrom: .markdown,
            sourceRefIds: ["source-1"],
            status: .extracted,
            tags: nil,
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )
        let canvasMap = CanvasMap(
            id: "canvas-1",
            projectId: project.id,
            title: "Canvas 1",
            status: .created,
            width: 2400,
            height: 1600,
            backgroundType: .plain,
            nodePlacementIds: [],
            edgeIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )

        try await projectRepository.save(project)
        try await nodeRepository.save(node)
        try await canvasMapRepository.save(canvasMap)
        store.upsertProject(project)
        store.upsertNode(node)
        store.upsertCanvasMap(canvasMap)

        let placement = try await useCase.execute(
            projectID: project.id,
            canvasMapID: canvasMap.id,
            nodeID: node.id
        )

        let updatedCanvasMap = try await canvasMapRepository.canvasMap(withID: canvasMap.id)
        let updatedNode = try await nodeRepository.node(withID: node.id)
        let storedPlacements = store.nodePlacements(for: canvasMap.id)

        XCTAssertEqual(placement.nodeId, node.id)
        XCTAssertEqual(updatedCanvasMap?.nodePlacementIds, [placement.id])
        XCTAssertEqual(updatedCanvasMap?.status, .collecting)
        XCTAssertEqual(updatedNode?.status, .placed)
        XCTAssertEqual(storedPlacements.count, 1)
        XCTAssertEqual(store.currentCanvasMap?.id, canvasMap.id)
    }
}
