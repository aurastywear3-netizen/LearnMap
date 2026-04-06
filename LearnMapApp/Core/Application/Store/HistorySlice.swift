import Foundation

struct HistorySlice: Equatable, Sendable {
    enum Scope: String, Sendable {
        case canvas
        case document
    }

    var undoDepth = 0
    var redoDepth = 0
    var activeScope: Scope?
    var lastMutationSummary: String?
}
