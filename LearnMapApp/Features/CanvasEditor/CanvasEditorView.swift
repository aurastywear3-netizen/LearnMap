import SwiftUI

private struct EdgeSelectionDraft {
    var fromPlacementID: EntityID
    var toPlacementID: EntityID
}

// Week 1 temporary canvas shell: keeps static placement rendering and straight-line edges
// only, without drag, zoom, or richer editing tools.
struct CanvasEditorView: View {
    let project: Project
    let canvasMap: CanvasMap
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var store: AppStore
    @State private var showingConnectSheet = false
    @State private var edgeDraft: EdgeSelectionDraft?
    @State private var actionErrorMessage: String?
    @State private var creatingEdge = false

    private var currentCanvasMap: CanvasMap {
        store.entities.canvasMaps.byID[canvasMap.id] ?? canvasMap
    }

    private var placements: [NodePlacement] {
        store.nodePlacements(for: currentCanvasMap.id)
    }

    private var edges: [Edge] {
        store.edges(for: currentCanvasMap.id)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    store.closeCanvasEditor()
                } label: {
                    Label("Back to Project", systemImage: "chevron.left")
                }

                Spacer()

                Text(project.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(currentCanvasMap.status.rawValue.capitalized)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)

            Divider()

            HStack {
                if placements.count >= 2 {
                    Button {
                        beginEdgeCreation()
                    } label: {
                        Label("Connect Nodes", systemImage: "line.diagonal")
                    }
                }

                Spacer()

                if creatingEdge {
                    ProgressView()
                        .controlSize(.small)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)

            ScrollView([.horizontal, .vertical]) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.secondary.opacity(0.08))
                        .frame(width: currentCanvasMap.width, height: currentCanvasMap.height)

                    ForEach(edges) { edge in
                        edgeLine(for: edge)
                    }

                    ForEach(placements) { placement in
                        nodeBlock(for: placement)
                            .frame(width: placement.width, height: placement.height)
                            .position(
                                x: placement.x + placement.width / 2,
                                y: placement.y + placement.height / 2
                            )
                    }
                }
                .padding(24)
            }
        }
        .navigationTitle(currentCanvasMap.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingConnectSheet) {
            NavigationStack {
                Form {
                    Section("Connection") {
                        Picker("From", selection: fromPlacementBinding) {
                            ForEach(placements) { placement in
                                Text(placementTitle(for: placement))
                                    .tag(placement.id)
                            }
                        }

                        Picker("To", selection: toPlacementBinding) {
                            ForEach(placements) { placement in
                                Text(placementTitle(for: placement))
                                    .tag(placement.id)
                            }
                        }
                    }
                }
                .navigationTitle("Connect Nodes")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingConnectSheet = false
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            Task {
                                await createEdge()
                            }
                        }
                    }
                }
            }
        }
        .alert("Canvas Action Failed", isPresented: actionErrorBinding) {
            Button("OK", role: .cancel) {
                actionErrorMessage = nil
            }
        } message: {
            Text(actionErrorMessage ?? "")
        }
    }

    private func nodeBlock(for placement: NodePlacement) -> some View {
        let node = store.entities.nodes.byID[placement.nodeId]

        return VStack(alignment: .leading, spacing: 6) {
            Text(node?.title ?? "Unknown Node")
                .font(.headline)
                .lineLimit(2)

            Text(node?.status.rawValue.capitalized ?? "Missing")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
        )
    }

    private func edgeLine(for edge: Edge) -> some View {
        let fromPlacement = store.entities.nodePlacements.byID[edge.fromNodePlacementId]
        let toPlacement = store.entities.nodePlacements.byID[edge.toNodePlacementId]

        return Path { path in
            guard let fromPlacement, let toPlacement else {
                return
            }

            path.move(to: centerPoint(for: fromPlacement))
            path.addLine(to: centerPoint(for: toPlacement))
        }
        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
    }

    private func centerPoint(for placement: NodePlacement) -> CGPoint {
        CGPoint(
            x: placement.x + placement.width / 2,
            y: placement.y + placement.height / 2
        )
    }

    private func placementTitle(for placement: NodePlacement) -> String {
        store.entities.nodes.byID[placement.nodeId]?.title ?? "Unknown Node"
    }

    private func beginEdgeCreation() {
        guard placements.count >= 2 else {
            return
        }

        edgeDraft = EdgeSelectionDraft(
            fromPlacementID: placements[0].id,
            toPlacementID: placements[1].id
        )
        showingConnectSheet = true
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

    private var fromPlacementBinding: Binding<EntityID> {
        Binding(
            get: { edgeDraft?.fromPlacementID ?? placements.first?.id ?? "" },
            set: { newValue in
                if edgeDraft == nil, let second = placements.dropFirst().first?.id {
                    edgeDraft = EdgeSelectionDraft(fromPlacementID: newValue, toPlacementID: second)
                } else {
                    edgeDraft?.fromPlacementID = newValue
                }
            }
        )
    }

    private var toPlacementBinding: Binding<EntityID> {
        Binding(
            get: { edgeDraft?.toPlacementID ?? placements.dropFirst().first?.id ?? "" },
            set: { newValue in
                if edgeDraft == nil, let first = placements.first?.id {
                    edgeDraft = EdgeSelectionDraft(fromPlacementID: first, toPlacementID: newValue)
                } else {
                    edgeDraft?.toPlacementID = newValue
                }
            }
        )
    }

    @MainActor
    private func createEdge() async {
        guard let edgeDraft else {
            return
        }

        creatingEdge = true
        defer { creatingEdge = false }

        do {
            _ = try await environment.createEdgeUseCase.execute(
                projectID: project.id,
                canvasMapID: currentCanvasMap.id,
                fromNodePlacementID: edgeDraft.fromPlacementID,
                toNodePlacementID: edgeDraft.toPlacementID
            )
            showingConnectSheet = false
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}
