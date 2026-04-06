import XCTest
@testable import LearnMapApp

final class DocumentModelTests: XCTestCase {
    func testPdfDocumentWrapsPdfSpecificState() {
        let pdfDocument = PdfDocument(
            id: "pdf-1",
            projectId: "project-1",
            title: "Reading Notes",
            fileName: "reading.pdf",
            filePath: "/tmp/reading.pdf",
            status: .imported,
            fileSize: 1204,
            mimeType: "application/pdf",
            pageCount: 12,
            annotationIds: ["annotation-1"],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )

        let document = Document.pdf(pdfDocument)

        XCTAssertEqual(document.type, .pdf)
        XCTAssertEqual(document.id, "pdf-1")
        XCTAssertEqual(document.annotationIds, ["annotation-1"])
        XCTAssertEqual(document.pdf?.pageCount, 12)
        XCTAssertNil(document.markdown)
    }

    func testMarkdownDocumentWrapsMarkdownSpecificState() {
        let markdownDocument = MarkdownDocument(
            id: "md-1",
            projectId: "project-1",
            title: "Outline",
            fileName: "outline.md",
            filePath: "/tmp/outline.md",
            status: .readable,
            fileSize: 512,
            mimeType: "text/markdown",
            outlineTree: [
                MarkdownOutlineItem(id: "heading-1", text: "Heading", level: 1)
            ],
            parsedBlocks: [
                MarkdownBlock(id: "block-1", type: .heading, text: "Heading", headingLevel: 1, order: 0)
            ],
            annotationIds: [],
            createdAt: "2026-04-06T00:00:00Z",
            updatedAt: "2026-04-06T00:00:00Z"
        )

        let document = Document.markdown(markdownDocument)

        XCTAssertEqual(document.type, .markdown)
        XCTAssertEqual(document.markdown?.outlineTree?.count, 1)
        XCTAssertEqual(document.markdown?.parsedBlocks?.first?.type, .heading)
        XCTAssertNil(document.pdf)
    }
}
