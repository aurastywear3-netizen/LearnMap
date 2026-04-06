import Foundation

protocol HistoryService: Sendable {
    func clearHistory() async
    func undo() async throws
    func redo() async throws
}
