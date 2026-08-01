import CoreData
import Foundation

public enum DeskStoreKind: String, CaseIterable, Sendable {
    case privateICloud
    case macLocal

    var configurationName: String {
        switch self {
        case .privateICloud: DeskManagedObjectModel.cloudConfiguration
        case .macLocal: DeskManagedObjectModel.localConfiguration
        }
    }
}

public enum DeskPersistentRecordKind: String, CaseIterable, Sendable {
    case source
    case evidenceLink
    case commitment
    case localOnlyRecord

    var entityName: String {
        switch self {
        case .source: DeskManagedObjectModel.sourceEntityName
        case .evidenceLink: DeskManagedObjectModel.evidenceLinkEntityName
        case .commitment: DeskManagedObjectModel.commitmentEntityName
        case .localOnlyRecord: DeskManagedObjectModel.localOnlyEntityName
        }
    }

    var requiredStore: DeskStoreKind {
        switch self {
        case .source, .evidenceLink, .commitment: .privateICloud
        case .localOnlyRecord: .macLocal
        }
    }
}

public enum DeskPersistenceError: Error, Equatable, Sendable {
    case recordRequiresStore(record: DeskPersistentRecordKind, required: DeskStoreKind)
    case storeNotLoaded(DeskStoreKind)
    case onlyManualCommitmentsSupported
    case invalidStoredCommitment
    case staleRevision(existing: Int64, attempted: Int64)
}

public enum DeskStoreRoutingPolicy {
    public static func validate(
        record: DeskPersistentRecordKind,
        destination: DeskStoreKind
    ) throws {
        guard destination == record.requiredStore else {
            throw DeskPersistenceError.recordRequiresStore(
                record: record,
                required: record.requiredStore
            )
        }
    }
}

/// A deliberately content-free local record used to exercise the structural
/// privacy boundary without introducing Gmail or processing-trace schemas.
public struct LocalOnlyRecord: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let payload: String
    public let createdAt: Date

    public init(id: UUID = UUID(), payload: String, createdAt: Date = Date()) {
        self.id = id
        self.payload = payload
        self.createdAt = createdAt
    }
}

public struct DeskPersistenceConfiguration: Sendable {
    public let storeDirectory: URL
    public let cloudKitContainerIdentifier: String?
    public let storeType: String
    public let includeMacLocalStore: Bool

    public init(
        storeDirectory: URL,
        cloudKitContainerIdentifier: String? = nil,
        storeType: String = NSSQLiteStoreType,
        includeMacLocalStore: Bool? = nil
    ) {
        self.storeDirectory = storeDirectory
        self.cloudKitContainerIdentifier = cloudKitContainerIdentifier
        self.storeType = storeType
        self.includeMacLocalStore = includeMacLocalStore ?? Self.includesMacLocalStoreByDefault
    }

    public static func inMemory(
        includeMacLocalStore: Bool? = nil
    ) -> DeskPersistenceConfiguration {
        DeskPersistenceConfiguration(
            storeDirectory: FileManager.default.temporaryDirectory
                .appendingPathComponent("DeskPersistence-\(UUID().uuidString)", isDirectory: true),
            storeType: NSInMemoryStoreType,
            includeMacLocalStore: includeMacLocalStore
        )
    }

    public static var includesMacLocalStoreByDefault: Bool {
        #if os(macOS)
        true
        #else
        false
        #endif
    }
}
