import Foundation

protocol DocumentProtocol: Identifiable, Sendable where ID == EntityID {
    var id: EntityID { get }
    var projectId: EntityID { get }
    var type: DocumentType { get }
    var title: String { get }
    var fileName: String { get }
    var filePath: String { get }
    var status: DocumentStatus { get }
    var fileSize: Double? { get }
    var mimeType: String? { get }
    var annotationIds: [EntityID] { get }
    var createdAt: ISODateString { get }
    var updatedAt: ISODateString { get }
}

struct PdfDocument: DocumentProtocol, Equatable {
    let id: EntityID
    var projectId: EntityID
    let type: DocumentType = .pdf
    var title: String
    var fileName: String
    var filePath: String
    var status: DocumentStatus
    var fileSize: Double?
    var mimeType: String?
    var pageCount: Int?
    var annotationIds: [EntityID]
    var createdAt: ISODateString
    var updatedAt: ISODateString
}

struct MarkdownDocument: DocumentProtocol, Equatable {
    let id: EntityID
    var projectId: EntityID
    let type: DocumentType = .markdown
    var title: String
    var fileName: String
    var filePath: String
    var status: DocumentStatus
    var fileSize: Double?
    var mimeType: String?
    var outlineTree: [MarkdownOutlineItem]?
    var parsedBlocks: [MarkdownBlock]?
    var annotationIds: [EntityID]
    var createdAt: ISODateString
    var updatedAt: ISODateString
}

enum Document: Identifiable, Equatable, Sendable {
    case pdf(PdfDocument)
    case markdown(MarkdownDocument)

    var id: EntityID {
        switch self {
        case .pdf(let document):
            return document.id
        case .markdown(let document):
            return document.id
        }
    }

    var projectId: EntityID {
        switch self {
        case .pdf(let document):
            return document.projectId
        case .markdown(let document):
            return document.projectId
        }
    }

    var type: DocumentType {
        switch self {
        case .pdf:
            return .pdf
        case .markdown:
            return .markdown
        }
    }

    var title: String {
        switch self {
        case .pdf(let document):
            return document.title
        case .markdown(let document):
            return document.title
        }
    }

    var fileName: String {
        switch self {
        case .pdf(let document):
            return document.fileName
        case .markdown(let document):
            return document.fileName
        }
    }

    var filePath: String {
        switch self {
        case .pdf(let document):
            return document.filePath
        case .markdown(let document):
            return document.filePath
        }
    }

    var status: DocumentStatus {
        switch self {
        case .pdf(let document):
            return document.status
        case .markdown(let document):
            return document.status
        }
    }

    var fileSize: Double? {
        switch self {
        case .pdf(let document):
            return document.fileSize
        case .markdown(let document):
            return document.fileSize
        }
    }

    var mimeType: String? {
        switch self {
        case .pdf(let document):
            return document.mimeType
        case .markdown(let document):
            return document.mimeType
        }
    }

    var annotationIds: [EntityID] {
        switch self {
        case .pdf(let document):
            return document.annotationIds
        case .markdown(let document):
            return document.annotationIds
        }
    }

    var createdAt: ISODateString {
        switch self {
        case .pdf(let document):
            return document.createdAt
        case .markdown(let document):
            return document.createdAt
        }
    }

    var updatedAt: ISODateString {
        switch self {
        case .pdf(let document):
            return document.updatedAt
        case .markdown(let document):
            return document.updatedAt
        }
    }

    var pdf: PdfDocument? {
        guard case .pdf(let document) = self else {
            return nil
        }

        return document
    }

    var markdown: MarkdownDocument? {
        guard case .markdown(let document) = self else {
            return nil
        }

        return document
    }

    func withStatus(
        _ status: DocumentStatus,
        updatedAt: ISODateString
    ) -> Document {
        switch self {
        case .pdf(var document):
            document.status = status
            document.updatedAt = updatedAt
            return .pdf(document)
        case .markdown(var document):
            document.status = status
            document.updatedAt = updatedAt
            return .markdown(document)
        }
    }
}
