import Foundation

struct EntityCollection<Entity: Identifiable & Equatable & Sendable>: Equatable, Sendable where Entity.ID == EntityID {
    private(set) var byID: [EntityID: Entity] = [:]
    private(set) var allIDs: [EntityID] = []

    init() {}

    var ordered: [Entity] {
        allIDs.compactMap { byID[$0] }
    }

    mutating func upsert(_ entity: Entity) {
        if byID[entity.id] == nil {
            allIDs.append(entity.id)
        }

        byID[entity.id] = entity
    }

    mutating func remove(id: EntityID) {
        byID.removeValue(forKey: id)
        allIDs.removeAll { $0 == id }
    }
}

struct EntityStore: Equatable, Sendable {
    var projects = EntityCollection<Project>()
    var documents = EntityCollection<Document>()
    var sourceRefs = EntityCollection<SourceRef>()
    var annotations = EntityCollection<Annotation>()
    var nodes = EntityCollection<Node>()
    var canvasMaps = EntityCollection<CanvasMap>()
    var nodePlacements = EntityCollection<NodePlacement>()
    var edges = EntityCollection<Edge>()
    var exportRecords = EntityCollection<ExportRecord>()
}
