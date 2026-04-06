import Foundation

struct Node: Identifiable, Equatable, Sendable {
    let id: EntityID
    var projectId: EntityID
    var title: String
    var content: String?
    var nodeType: NodeType
    var createdFrom: NodeCreatedFrom
    var sourceRefIds: [EntityID]
    var status: NodeStatus
    var tags: [String]?
    var createdAt: ISODateString
    var updatedAt: ISODateString
}

extension Node {
    func withStatus(
        _ status: NodeStatus,
        updatedAt: ISODateString
    ) -> Node {
        var node = self
        node.status = status
        node.updatedAt = updatedAt
        return node
    }
}
