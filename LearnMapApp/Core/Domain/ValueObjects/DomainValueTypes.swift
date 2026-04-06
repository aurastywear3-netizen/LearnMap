import Foundation

typealias EntityID = String
typealias ISODateString = String

enum ProjectStatus: String, CaseIterable, Sendable {
    case created
    case active
    case reviewing
    case archived
}

enum DocumentType: String, CaseIterable, Sendable {
    case pdf
    case markdown
}

enum DocumentStatus: String, CaseIterable, Sendable {
    case imported
    case parsed
    case readable
    case annotated
    case extractable
    case archived
}

enum NodeType: String, CaseIterable, Sendable {
    case free
    case concept
    case question
    case error
    case method
    case summary
}

enum NodeCreatedFrom: String, CaseIterable, Sendable {
    case manual
    case pdf
    case markdown
}

enum NodeStatus: String, CaseIterable, Sendable {
    case draft
    case extracted
    case placed
    case linked
    case reviewed
    case exported
    case archived
}

enum CanvasMapStatus: String, CaseIterable, Sendable {
    case created
    case collecting
    case organizing
    case reviewReady = "review_ready"
    case exported
    case archived
}

enum SourceLocationType: String, CaseIterable, Sendable {
    case pdfPage = "pdf_page"
    case pdfSelection = "pdf_selection"
    case mdHeading = "md_heading"
    case mdParagraph = "md_paragraph"
}

enum AnnotationType: String, CaseIterable, Sendable {
    case ink
    case highlight
    case shape
    case textNote = "text_note"
}

enum EdgeRelationType: String, CaseIterable, Sendable {
    case generic
}

enum ExportFormat: String, CaseIterable, Sendable {
    case markdown
    case text
}

enum BackgroundType: String, CaseIterable, Sendable {
    case plain
    case grid
}

enum MarkdownBlockType: String, CaseIterable, Sendable {
    case heading
    case paragraph
    case list
    case blockquote
    case code
    case hr
}

struct MarkdownOutlineItem: Identifiable, Equatable, Sendable {
    let id: String
    var text: String
    var level: Int
    var children: [MarkdownOutlineItem]

    init(
        id: String,
        text: String,
        level: Int,
        children: [MarkdownOutlineItem] = []
    ) {
        self.id = id
        self.text = text
        self.level = level
        self.children = children
    }
}

struct MarkdownBlock: Identifiable, Equatable, Sendable {
    let id: String
    var type: MarkdownBlockType
    var text: String
    var headingLevel: Int?
    var order: Int
}

struct PdfPageLocationValue: Equatable, Sendable {
    var page: Int
}

struct PdfSelectionLocationValue: Equatable, Sendable {
    var page: Int
    var selectionText: String?
}

struct MdHeadingLocationValue: Equatable, Sendable {
    var headingPath: [String]
    var headingLevel: Int
}

struct MdParagraphLocationValue: Equatable, Sendable {
    var headingPath: [String]
    var paragraphIndex: Int
}

enum SourceLocationValue: Equatable, Sendable {
    case pdfPage(PdfPageLocationValue)
    case pdfSelection(PdfSelectionLocationValue)
    case mdHeading(MdHeadingLocationValue)
    case mdParagraph(MdParagraphLocationValue)
}

struct InkAnnotationPayload: Equatable, Sendable {
    var points: [[Double]]
    var lineWidth: Double
}

struct HighlightAnnotationPayload: Equatable, Sendable {
    var rects: [[Double]]
    var text: String?
}

struct ShapeAnnotationPayload: Equatable, Sendable {
    enum Shape: String, CaseIterable, Sendable {
        case rect
        case ellipse
        case arrow
    }

    var shape: Shape
    var rect: [Double]
}

struct TextNoteAnnotationPayload: Equatable, Sendable {
    var text: String
    var anchor: [Double]
}

enum AnnotationPayload: Equatable, Sendable {
    case ink(InkAnnotationPayload)
    case highlight(HighlightAnnotationPayload)
    case shape(ShapeAnnotationPayload)
    case textNote(TextNoteAnnotationPayload)
}
