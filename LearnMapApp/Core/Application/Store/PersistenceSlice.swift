import Foundation

struct PersistenceSlice: Equatable, Sendable {
    var projectDirty = false
    var entitiesDirty = false
    var dirtyAnnotationDocumentIDs: [EntityID] = []
    var lastSavedAt: ISODateString?
    var lastSaveError: String?
    var isSaving = false
}
