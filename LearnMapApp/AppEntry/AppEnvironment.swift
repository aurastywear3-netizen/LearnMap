import Foundation
import Combine

final class AppEnvironment: ObservableObject {
    let coordinator: AppCoordinator
    let store: AppStore
    let projectRepository: ProjectRepository
    let documentRepository: DocumentRepository
    let nodeRepository: NodeRepository
    let canvasMapRepository: CanvasMapRepository
    let edgeRepository: EdgeRepository
    let createProjectUseCase: CreateProjectUseCase
    let importPdfUseCase: ImportPdfUseCase
    let importMarkdownUseCase: ImportMarkdownUseCase
    let openDocumentUseCase: OpenDocumentUseCase
    let extractNodeFromPdfUseCase: ExtractNodeFromPdfUseCase
    let extractNodeFromMarkdownUseCase: ExtractNodeFromMarkdownUseCase
    let createCanvasUseCase: CreateCanvasUseCase
    let addNodeToCanvasUseCase: AddNodeToCanvasUseCase
    let createEdgeUseCase: CreateEdgeUseCase

    init(
        coordinator: AppCoordinator,
        store: AppStore,
        projectRepository: ProjectRepository,
        documentRepository: DocumentRepository,
        nodeRepository: NodeRepository,
        canvasMapRepository: CanvasMapRepository,
        edgeRepository: EdgeRepository,
        createProjectUseCase: CreateProjectUseCase,
        importPdfUseCase: ImportPdfUseCase,
        importMarkdownUseCase: ImportMarkdownUseCase,
        openDocumentUseCase: OpenDocumentUseCase,
        extractNodeFromPdfUseCase: ExtractNodeFromPdfUseCase,
        extractNodeFromMarkdownUseCase: ExtractNodeFromMarkdownUseCase,
        createCanvasUseCase: CreateCanvasUseCase,
        addNodeToCanvasUseCase: AddNodeToCanvasUseCase,
        createEdgeUseCase: CreateEdgeUseCase
    ) {
        self.coordinator = coordinator
        self.store = store
        self.projectRepository = projectRepository
        self.documentRepository = documentRepository
        self.nodeRepository = nodeRepository
        self.canvasMapRepository = canvasMapRepository
        self.edgeRepository = edgeRepository
        self.createProjectUseCase = createProjectUseCase
        self.importPdfUseCase = importPdfUseCase
        self.importMarkdownUseCase = importMarkdownUseCase
        self.openDocumentUseCase = openDocumentUseCase
        self.extractNodeFromPdfUseCase = extractNodeFromPdfUseCase
        self.extractNodeFromMarkdownUseCase = extractNodeFromMarkdownUseCase
        self.createCanvasUseCase = createCanvasUseCase
        self.addNodeToCanvasUseCase = addNodeToCanvasUseCase
        self.createEdgeUseCase = createEdgeUseCase
    }

    static func bootstrap() -> AppEnvironment {
        let store = AppStore()
        let projectRepository = ProjectRepositoryImpl()
        let documentRepository = DocumentRepositoryImpl()
        let nodeRepository = NodeRepositoryImpl()
        let canvasMapRepository = CanvasMapRepositoryImpl()
        let edgeRepository = EdgeRepositoryImpl()
        let createProjectUseCase = CreateProjectUseCase(
            projectRepository: projectRepository,
            store: store
        )
        let importPdfUseCase = ImportPdfUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            parser: PDFParser(),
            store: store
        )
        let importMarkdownUseCase = ImportMarkdownUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            parser: MarkdownParser(),
            store: store
        )
        let openDocumentUseCase = OpenDocumentUseCase(
            documentRepository: documentRepository,
            store: store
        )
        let extractNodeFromPdfUseCase = ExtractNodeFromPdfUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            nodeRepository: nodeRepository,
            store: store
        )
        let extractNodeFromMarkdownUseCase = ExtractNodeFromMarkdownUseCase(
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            nodeRepository: nodeRepository,
            store: store
        )
        let createCanvasUseCase = CreateCanvasUseCase(
            projectRepository: projectRepository,
            canvasMapRepository: canvasMapRepository,
            store: store
        )
        let addNodeToCanvasUseCase = AddNodeToCanvasUseCase(
            projectRepository: projectRepository,
            nodeRepository: nodeRepository,
            canvasMapRepository: canvasMapRepository,
            store: store
        )
        let createEdgeUseCase = CreateEdgeUseCase(
            projectRepository: projectRepository,
            canvasMapRepository: canvasMapRepository,
            edgeRepository: edgeRepository,
            store: store
        )

        return AppEnvironment(
            coordinator: AppCoordinator(),
            store: store,
            projectRepository: projectRepository,
            documentRepository: documentRepository,
            nodeRepository: nodeRepository,
            canvasMapRepository: canvasMapRepository,
            edgeRepository: edgeRepository,
            createProjectUseCase: createProjectUseCase,
            importPdfUseCase: importPdfUseCase,
            importMarkdownUseCase: importMarkdownUseCase,
            openDocumentUseCase: openDocumentUseCase,
            extractNodeFromPdfUseCase: extractNodeFromPdfUseCase,
            extractNodeFromMarkdownUseCase: extractNodeFromMarkdownUseCase,
            createCanvasUseCase: createCanvasUseCase,
            addNodeToCanvasUseCase: addNodeToCanvasUseCase,
            createEdgeUseCase: createEdgeUseCase
        )
    }
}
