import Foundation

struct UISlice: Equatable, Sendable {
    var currentProjectId: EntityID?
    var currentDocumentId: EntityID?
    var currentCanvasMapId: EntityID?
    var documentViewer = DocumentViewerUIState()
    var canvasView = CanvasViewUIState()
    var dialogs = DialogUIState()
    var transient = TransientUIState()
}

struct DocumentViewerUIState: Equatable, Sendable {
    var mode: DocumentType?
    var markdownSourceText: String?
    var loadErrorMessage: String?
    var currentPDFPage: Int = 1
    var selectedText: String?
    var selectedBlockID: String?
    var rightPanelOpen = false
}

struct CanvasViewUIState: Equatable, Sendable {
    enum ActiveTool: String, CaseIterable, Sendable {
        case select
        case createNode
        case connect
        case handwrite
        case erase
    }

    var zoom: Double = 1.0
    var panX: Double = 0
    var panY: Double = 0
    var selectedNodePlacementIDs: [EntityID] = []
    var selectedEdgeIDs: [EntityID] = []
    var activeTool: ActiveTool = .select
    var leftPanelOpen = true
}

struct DialogUIState: Equatable, Sendable {
    var exportOpen = false
    var importOpen = false
    var createProjectOpen = false
    var createCanvasOpen = false
}

struct TransientUIState: Equatable, Sendable {
    var importing = false
    var parsing = false
    var saving = false
    var exporting = false
    var errorMessage: String?
}
