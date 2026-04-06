import Foundation

enum DocumentRepositoryImplError: LocalizedError {
    case applicationSupportUnavailable

    var errorDescription: String? {
        switch self {
        case .applicationSupportUnavailable:
            return "Application Support directory is unavailable."
        }
    }
}

// Day 3 temporary repository: keeps document metadata in memory and copies imports into a
// minimal Application Support directory until project-scoped persistence is introduced.
actor DocumentRepositoryImpl: DocumentRepository {
    private let fileManager: FileManager
    private let importsDirectoryURLProvider: @Sendable () throws -> URL
    private var orderedIDs: [EntityID] = []
    private var documentsByID: [EntityID: Document] = [:]

    init(
        fileManager: FileManager = .default,
        importsDirectoryURLProvider: @escaping @Sendable () throws -> URL = DocumentRepositoryImpl.defaultImportsDirectory
    ) {
        self.fileManager = fileManager
        self.importsDirectoryURLProvider = importsDirectoryURLProvider
    }

    func fetchDocuments(in projectID: EntityID) async throws -> [Document] {
        orderedIDs
            .compactMap { documentsByID[$0] }
            .filter { $0.projectId == projectID }
    }

    func document(withID id: EntityID) async throws -> Document? {
        documentsByID[id]
    }

    func loadMarkdownText(for documentID: EntityID) async throws -> String {
        guard let document = documentsByID[documentID], let markdownDocument = document.markdown else {
            return ""
        }

        return try String(contentsOfFile: markdownDocument.filePath, encoding: .utf8)
    }

    func storeImportedFile(
        from sourceURL: URL,
        as documentID: EntityID,
        preferredPathExtension: String?
    ) async throws -> URL {
        let importsDirectory = try importsDirectoryURLProvider()
        try fileManager.createDirectory(
            at: importsDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )

        let resolvedExtension = normalizedPathExtension(
            preferredPathExtension ?? sourceURL.pathExtension
        )

        var destinationURL = importsDirectory.appendingPathComponent(documentID, isDirectory: false)
        if let resolvedExtension {
            destinationURL.appendPathExtension(resolvedExtension)
        }

        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }

        let hasSecurityScopedAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if hasSecurityScopedAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        return destinationURL
    }

    func save(_ document: Document) async throws {
        if documentsByID[document.id] == nil {
            orderedIDs.append(document.id)
        }

        documentsByID[document.id] = document
    }

    private func normalizedPathExtension(_ rawExtension: String?) -> String? {
        guard let rawExtension else {
            return nil
        }

        let trimmed = rawExtension.trimmingCharacters(in: CharacterSet(charactersIn: "."))
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func defaultImportsDirectory() throws -> URL {
        guard let applicationSupportDirectory = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw DocumentRepositoryImplError.applicationSupportUnavailable
        }

        return applicationSupportDirectory
            .appendingPathComponent("LearnMapApp", isDirectory: true)
            .appendingPathComponent("imports", isDirectory: true)
    }
}
