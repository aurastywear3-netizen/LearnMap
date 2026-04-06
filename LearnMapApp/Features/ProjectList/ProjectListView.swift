import SwiftUI

struct ProjectListView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var store: AppStore

    @State private var isCreateSheetPresented = false

    var body: some View {
        List(store.allProjects) { project in
            Button {
                store.selectProject(project.id)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Status: \(project.status.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .listRowBackground(store.ui.currentProjectId == project.id ? Color.accentColor.opacity(0.12) : Color.clear)
        }
        .overlay {
            if store.allProjects.isEmpty {
                ContentUnavailableView(
                    "No Projects Yet",
                    systemImage: "square.stack.3d.up",
                    description: Text("Create your first project to start the Week 1 prototype flow.")
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isCreateSheetPresented = true
                } label: {
                    Label("New Project", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $isCreateSheetPresented) {
            CreateProjectSheet(
                isPresented: $isCreateSheetPresented,
                createProjectUseCase: environment.createProjectUseCase
            )
        }
    }
}

private struct CreateProjectSheet: View {
    @EnvironmentObject private var store: AppStore
    @Binding var isPresented: Bool

    let createProjectUseCase: CreateProjectUseCase

    @State private var name = ""
    @State private var description = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Project Info") {
                    TextField("Project Name", text: $name)
                    TextField("Description (Optional)", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }

                if let errorMessage {
                    Section("Error") {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New Project")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        submit()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSubmitting)
                }
            }
        }
    }

    private func submit() {
        errorMessage = nil
        isSubmitting = true

        Task {
            do {
                _ = try await createProjectUseCase.execute(
                    name: name,
                    description: description
                )

                await MainActor.run {
                    store.setTransientError(nil)
                    isSubmitting = false
                    isPresented = false
                }
            } catch {
                await MainActor.run {
                    let message = (error as? LocalizedError)?.errorDescription ?? "Failed to create project."
                    store.setTransientError(message)
                    errorMessage = message
                    isSubmitting = false
                }
            }
        }
    }
}
