import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationSplitView {
            ProjectListView()
                .navigationTitle("LearnMap")
        } detail: {
            if let project = store.currentProject {
                if let document = store.currentDocument {
                    DocumentViewerContainerView(project: project, document: document)
                } else if let canvasMap = store.currentCanvasMap {
                    CanvasEditorView(project: project, canvasMap: canvasMap)
                } else {
                    ProjectHomeView(project: project)
                }
            } else {
                ContentUnavailableView(
                    "No Project Selected",
                    systemImage: "folder",
                    description: Text("Create a project or select one from the list to enter the workspace.")
                )
            }
        }
    }
}

#Preview {
    let environment = AppEnvironment.bootstrap()

    return RootView()
        .environmentObject(environment)
        .environmentObject(environment.store)
}
