import Foundation
import Combine

final class AppStore: ObservableObject {
    @Published private(set) var entities = EntityStore()
    @Published private(set) var ui = UISlice()
    @Published private(set) var persistence = PersistenceSlice()
    @Published private(set) var history = HistorySlice()

    var allProjects: [Project] {
        entities.projects.ordered
    }

    var allDocuments: [Document] {
        entities.documents.ordered
    }

    var allNodes: [Node] {
        entities.nodes.ordered
    }

    var allCanvasMaps: [CanvasMap] {
        entities.canvasMaps.ordered
    }

    var allNodePlacements: [NodePlacement] {
        entities.nodePlacements.ordered
    }

    var allEdges: [Edge] {
        entities.edges.ordered
    }

    var currentProject: Project? {
        guard let currentProjectId = ui.currentProjectId else {
            return nil
        }

        return entities.projects.byID[currentProjectId]
    }

    var currentDocument: Document? {
        guard let currentDocumentId = ui.currentDocumentId else {
            return nil
        }

        return entities.documents.byID[currentDocumentId]
    }

    var currentCanvasMap: CanvasMap? {
        guard let currentCanvasMapId = ui.currentCanvasMapId else {
            return nil
        }

        return entities.canvasMaps.byID[currentCanvasMapId]
    }

    func documents(for projectID: EntityID) -> [Document] {
        if let project = entities.projects.byID[projectID] {
            return project.documentIds.compactMap { entities.documents.byID[$0] }
        }

        return entities.documents.ordered.filter { $0.projectId == projectID }
    }

    func nodes(for projectID: EntityID) -> [Node] {
        if let project = entities.projects.byID[projectID] {
            return project.nodeIds.compactMap { entities.nodes.byID[$0] }
        }

        return entities.nodes.ordered.filter { $0.projectId == projectID }
    }

    func canvasMaps(for projectID: EntityID) -> [CanvasMap] {
        if let project = entities.projects.byID[projectID] {
            return project.canvasMapIds.compactMap { entities.canvasMaps.byID[$0] }
        }

        return entities.canvasMaps.ordered.filter { $0.projectId == projectID }
    }

    func nodePlacements(for canvasMapID: EntityID) -> [NodePlacement] {
        if let canvasMap = entities.canvasMaps.byID[canvasMapID] {
            return canvasMap.nodePlacementIds.compactMap { entities.nodePlacements.byID[$0] }
        }

        return entities.nodePlacements.ordered.filter { $0.canvasMapId == canvasMapID }
    }

    func edges(for canvasMapID: EntityID) -> [Edge] {
        if let canvasMap = entities.canvasMaps.byID[canvasMapID] {
            return canvasMap.edgeIds.compactMap { entities.edges.byID[$0] }
        }

        return entities.edges.ordered.filter { $0.canvasMapId == canvasMapID }
    }

    func selectProject(_ projectID: EntityID?) {
        if ui.currentProjectId != projectID {
            closeDocumentViewer()
            closeCanvasEditor()
        }
        ui.currentProjectId = projectID
    }

    func selectDocument(_ documentID: EntityID?) {
        ui.currentDocumentId = documentID
    }

    func selectCanvasMap(_ canvasMapID: EntityID?) {
        ui.currentCanvasMapId = canvasMapID
    }

    func replaceEntities(_ entities: EntityStore) {
        self.entities = entities
    }

    func upsertProject(_ project: Project) {
        entities.projects.upsert(project)
    }

    func upsertDocument(_ document: Document) {
        entities.documents.upsert(document)
    }

    func upsertSourceRef(_ sourceRef: SourceRef) {
        entities.sourceRefs.upsert(sourceRef)
    }

    func upsertNode(_ node: Node) {
        entities.nodes.upsert(node)
    }

    func upsertCanvasMap(_ canvasMap: CanvasMap) {
        entities.canvasMaps.upsert(canvasMap)
    }

    func upsertNodePlacement(_ nodePlacement: NodePlacement) {
        entities.nodePlacements.upsert(nodePlacement)
    }

    func upsertEdge(_ edge: Edge) {
        entities.edges.upsert(edge)
    }

    func openDocumentViewer(
        document: Document,
        markdownSourceText: String?,
        loadErrorMessage: String?
    ) {
        ui.currentCanvasMapId = nil
        ui.currentDocumentId = document.id
        ui.documentViewer.mode = document.type
        ui.documentViewer.markdownSourceText = markdownSourceText
        ui.documentViewer.loadErrorMessage = loadErrorMessage
    }

    func openCanvasEditor(_ canvasMapID: EntityID) {
        closeDocumentViewer()
        ui.currentCanvasMapId = canvasMapID
    }

    func closeDocumentViewer() {
        ui.currentDocumentId = nil
        ui.documentViewer.mode = nil
        ui.documentViewer.markdownSourceText = nil
        ui.documentViewer.loadErrorMessage = nil
        ui.documentViewer.currentPDFPage = 1
        ui.documentViewer.selectedText = nil
        ui.documentViewer.selectedBlockID = nil
    }

    func closeCanvasEditor() {
        ui.currentCanvasMapId = nil
    }

    func setTransientError(_ message: String?) {
        ui.transient.errorMessage = message
    }
}
