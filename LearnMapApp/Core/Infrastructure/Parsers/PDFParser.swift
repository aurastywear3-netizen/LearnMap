import Foundation
#if canImport(PDFKit)
import PDFKit
#endif

struct PDFParser: DocumentParser {
    func prepareDocument(
        id: EntityID,
        from sourceURL: URL,
        projectID: EntityID,
        createdAt: ISODateString
    ) async throws -> Document {
        let fileResourceValues = try? sourceURL.resourceValues(forKeys: [.fileSizeKey])
        let pageCount: Int?

        #if canImport(PDFKit)
        pageCount = PDFDocument(url: sourceURL)?.pageCount
        #else
        pageCount = nil
        #endif

        let document = PdfDocument(
            id: id,
            projectId: projectID,
            title: sourceURL.deletingPathExtension().lastPathComponent,
            fileName: sourceURL.lastPathComponent,
            filePath: sourceURL.path,
            status: .imported,
            fileSize: fileResourceValues?.fileSize.map(Double.init),
            mimeType: "application/pdf",
            pageCount: pageCount,
            annotationIds: [],
            createdAt: createdAt,
            updatedAt: createdAt
        )

        return .pdf(document)
    }
}
