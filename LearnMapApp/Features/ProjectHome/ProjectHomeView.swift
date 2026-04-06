import SwiftUI
import UniformTypeIdentifiers

private struct CanvasSelectionTarget: Identifiable {
    let id: EntityID
}

struct ProjectHomeView: View {
    let project: Project
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var store: AppStore
    @State private var showingPDFImporter = false
    @State private var showingMarkdownImporter = false
    @State private var showingCanvasCreationSheet = false
    @State private var newCanvasTitle = ""
    @State private var canvasSelectionTarget: CanvasSelectionTarget?
    @State private var actionErrorMessage: String?
    @State private var importInFlight = false

    private var currentProject: Project {
        store.entities.projects.byID[project.id] ?? project
    }

    private var documents: [Document] {
        store.documents(for: currentProject.id)
    }

    private var nodes: [Node] {
        store.nodes(for: currentProject.id)
    }

    private var canvasMaps: [CanvasMap] {
        store.canvasMaps(for: currentProject.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(currentProject.name)
                    .font(.largeTitle.weight(.semibold))

                if let description = currentProject.description, description.isEmpty == false {
                    Text(description)
                        .foregroundStyle(.secondary)
                }

                Divider()

                Text("Project Home")
                    .font(.headline)

                Text("The Week 1 prototype chain is connected here: import source material, extract nodes, create a canvas, and assemble a minimal map.")
                    .foregroundStyle(.secondary)

                HStack(spacing: 24) {
                    statBlock(title: "Documents", value: currentProject.documentIds.count)
                    statBlock(title: "Nodes", value: currentProject.nodeIds.count)
                    statBlock(title: "Canvas Maps", value: currentProject.canvasMapIds.count)
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Canvas Maps")
                            .font(.title3.weight(.semibold))
                        Spacer()
                        Button {
                            newCanvasTitle = ""
                            showingCanvasCreationSheet = true
                        } label: {
                            Label("New Canvas", systemImage: "plus.rectangle.on.rectangle")
                        }
                    }

                    if canvasMaps.isEmpty {
                        ContentUnavailableView(
                            "No Canvas Yet",
                            systemImage: "rectangle.on.rectangle",
                            description: Text("Create a canvas to start organizing extracted nodes.")
                        )
                    } else {
                        VStack(spacing: 12) {
                            ForEach(canvasMaps) { canvasMap in
                                canvasRowButton(canvasMap)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Documents")
                            .font(.title3.weight(.semibold))
                        Spacer()
                        if importInFlight {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }

                    if documents.isEmpty {
                        ContentUnavailableView(
                            "No Documents Yet",
                            systemImage: "doc",
                            description: Text("Import a PDF or Markdown file to populate this project's source material list.")
                        )
                    } else {
                        VStack(spacing: 12) {
                            ForEach(documents) { document in
                                documentRowButton(document)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Nodes")
                        .font(.title3.weight(.semibold))

                    if nodes.isEmpty {
                        ContentUnavailableView(
                            "No Nodes Yet",
                            systemImage: "square.text.square",
                            description: Text("Open a PDF or Markdown document and extract a node to populate this project's node pool.")
                        )
                    } else {
                        VStack(spacing: 12) {
                            ForEach(nodes) { node in
                                nodeRow(node)
                            }
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(24)
        }
        .navigationTitle(currentProject.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Import PDF") {
                        showingPDFImporter = true
                    }

                    Button("Import Markdown") {
                        showingMarkdownImporter = true
                    }
                } label: {
                    Label("Import", systemImage: "plus")
                }
            }
        }
        .fileImporter(
            isPresented: $showingPDFImporter,
            allowedContentTypes: [.pdf],
            onCompletion: handlePDFImportSelection
        )
        .fileImporter(
            isPresented: $showingMarkdownImporter,
            allowedContentTypes: [.learnMapMarkdown],
            onCompletion: handleMarkdownImportSelection
        )
        .alert("Action Failed", isPresented: actionErrorBinding) {
            Button("OK", role: .cancel) {
                actionErrorMessage = nil
            }
        } message: {
            Text(actionErrorMessage ?? "")
        }
        .sheet(isPresented: $showingCanvasCreationSheet) {
            NavigationStack {
                Form {
                    Section("Canvas") {
                        TextField("Title", text: $newCanvasTitle)
                    }
                }
                .navigationTitle("Create Canvas")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingCanvasCreationSheet = false
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            Task {
                                await createCanvas()
                            }
                        }
                    }
                }
            }
        }
        .sheet(item: $canvasSelectionTarget) { target in
            canvasSelectionSheet(for: target.id)
        }
    }

    private func statBlock(title: String, value: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(value)")
                .font(.title2.weight(.semibold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func documentRow(_ document: Document) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(document.title)
                    .font(.headline)
                Spacer()
                Text(document.type.rawValue.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(document.fileName)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Text(displayStatus(document.status))
                if let pdfDocument = document.pdf, let pageCount = pdfDocument.pageCount {
                    Text("\(pageCount) pages")
                }
                if let markdownDocument = document.markdown, let blockCount = markdownDocument.parsedBlocks?.count {
                    Text("\(blockCount) blocks")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func documentRowButton(_ document: Document) -> some View {
        Button {
            Task {
                await openDocument(document.id)
            }
        } label: {
            documentRow(document)
        }
        .buttonStyle(.plain)
    }

    private func nodeRow(_ node: Node) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(node.title)
                    .font(.headline)
                Spacer()
                Text(node.createdFrom.rawValue.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if let content = node.content, content.isEmpty == false {
                Text(content)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Text(node.status.rawValue.capitalized)
                .font(.caption)
                .foregroundStyle(.secondary)

            if canvasMaps.isEmpty == false {
                Divider()

                Button {
                    if canvasMaps.count == 1, let onlyCanvas = canvasMaps.first {
                        Task {
                            await addNode(node.id, to: onlyCanvas.id)
                        }
                    } else {
                        canvasSelectionTarget = CanvasSelectionTarget(id: node.id)
                    }
                } label: {
                    Label("Add to Canvas", systemImage: "plus.rectangle.on.rectangle")
                        .font(.caption.weight(.semibold))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func canvasRowButton(_ canvasMap: CanvasMap) -> some View {
        Button {
            store.openCanvasEditor(canvasMap.id)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(canvasMap.title)
                        .font(.headline)
                    Spacer()
                    Text(canvasMap.status.rawValue.capitalized)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text("\(canvasMap.nodePlacementIds.count) node blocks")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func canvasSelectionSheet(for nodeID: EntityID) -> some View {
        NavigationStack {
            List(canvasMaps) { canvasMap in
                Button {
                    Task {
                        await addNode(nodeID, to: canvasMap.id)
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(canvasMap.title)
                        Text("\(canvasMap.nodePlacementIds.count) node blocks")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Choose Canvas")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        canvasSelectionTarget = nil
                    }
                }
            }
        }
    }

    private var actionErrorBinding: Binding<Bool> {
        Binding(
            get: { actionErrorMessage != nil },
            set: { isPresented in
                if isPresented == false {
                    actionErrorMessage = nil
                }
            }
        )
    }

    private func handlePDFImportSelection(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            Task {
                await importPDF(from: url)
            }
        case .failure(let error):
            actionErrorMessage = error.localizedDescription
        }
    }

    private func handleMarkdownImportSelection(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            Task {
                await importMarkdown(from: url)
            }
        case .failure(let error):
            actionErrorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func importPDF(from sourceURL: URL) async {
        importInFlight = true
        defer { importInFlight = false }

        do {
            _ = try await environment.importPdfUseCase.execute(
                projectID: currentProject.id,
                sourceURL: sourceURL
            )
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func importMarkdown(from sourceURL: URL) async {
        importInFlight = true
        defer { importInFlight = false }

        do {
            _ = try await environment.importMarkdownUseCase.execute(
                projectID: currentProject.id,
                sourceURL: sourceURL
            )
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    private func displayStatus(_ status: DocumentStatus) -> String {
        status.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }

    @MainActor
    private func openDocument(_ documentID: EntityID) async {
        do {
            try await environment.openDocumentUseCase.execute(documentID: documentID)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func createCanvas() async {
        do {
            _ = try await environment.createCanvasUseCase.execute(
                projectID: currentProject.id,
                title: newCanvasTitle
            )
            showingCanvasCreationSheet = false
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func addNode(_ nodeID: EntityID, to canvasMapID: EntityID) async {
        do {
            _ = try await environment.addNodeToCanvasUseCase.execute(
                projectID: currentProject.id,
                canvasMapID: canvasMapID,
                nodeID: nodeID
            )
            canvasSelectionTarget = nil
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}

private extension UTType {
    static var learnMapMarkdown: UTType {
        UTType(filenameExtension: "md") ?? .plainText
    }
}
