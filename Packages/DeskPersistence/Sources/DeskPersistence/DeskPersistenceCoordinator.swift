import CoreData
import DeskCore
import Foundation

public final class DeskPersistenceCoordinator: @unchecked Sendable {
    let container: NSPersistentCloudKitContainer

    public init(configuration: DeskPersistenceConfiguration) throws {
        if configuration.storeType != NSInMemoryStoreType {
            try FileManager.default.createDirectory(
                at: configuration.storeDirectory,
                withIntermediateDirectories: true
            )
        }

        container = NSPersistentCloudKitContainer(
            name: "Desk",
            managedObjectModel: DeskManagedObjectModel.make()
        )
        container.persistentStoreDescriptions = Self.makeStoreDescriptions(
            configuration: configuration
        )
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergePolicy(
            merge: .mergeByPropertyObjectTrumpMergePolicyType
        )
    }

    public func loadPersistentStores() async throws {
        let expectedStoreCount = container.persistentStoreDescriptions.count
        if container.persistentStoreCoordinator.persistentStores.count == expectedStoreCount {
            return
        }

        try await withCheckedThrowingContinuation { continuation in
            let accumulator = StoreLoadAccumulator(
                expectedStoreCount: expectedStoreCount,
                continuation: continuation
            )

            container.loadPersistentStores { _, error in
                accumulator.record(error: error)
            }
        }
    }

    public var loadedStoreKinds: Set<DeskStoreKind> {
        Set(
            container.persistentStoreCoordinator.persistentStores.compactMap { store in
                DeskStoreKind.allCases.first { $0.configurationName == store.configurationName }
            }
        )
    }

    public func saveLocalOnlyRecord(
        _ record: LocalOnlyRecord,
        destination: DeskStoreKind = .macLocal
    ) async throws {
        try DeskStoreRoutingPolicy.validate(record: .localOnlyRecord, destination: destination)
        let store = try persistentStore(for: destination)

        try await performBackgroundTask { context in
            let object = DeskStoredLocalOnlyRecord(
                entity: try Self.entityDescription(
                    named: DeskManagedObjectModel.localOnlyEntityName,
                    in: context
                ),
                insertInto: context
            )
            object.id = record.id
            object.payload = record.payload
            object.createdAt = record.createdAt
            context.assign(object, to: store)
            try context.save()
        }
    }

    public func saveManualCommitment(_ commitment: Commitment) async throws {
        guard commitment.origin == .manual else {
            throw DeskPersistenceError.onlyManualCommitmentsSupported
        }

        let store = try persistentStore(for: .privateICloud)
        try await performBackgroundTask { context in
            let request = NSFetchRequest<DeskStoredCommitment>(
                entityName: DeskManagedObjectModel.commitmentEntityName
            )
            request.predicate = NSPredicate(format: "id == %@", commitment.id as NSUUID)
            request.affectedStores = [store]
            request.fetchLimit = 2
            let matches = try context.fetch(request)

            guard matches.count < 2 else {
                throw DeskPersistenceError.invalidStoredCommitment
            }

            let object: DeskStoredCommitment
            if let existing = matches.first {
                if existing.revision > commitment.revision {
                    throw DeskPersistenceError.staleRevision(
                        existing: existing.revision,
                        attempted: commitment.revision
                    )
                }
                if existing.revision == commitment.revision {
                    guard Self.matches(existing, commitment: commitment) else {
                        throw DeskPersistenceError.staleRevision(
                            existing: existing.revision,
                            attempted: commitment.revision
                        )
                    }
                    return
                }
                object = existing
            } else {
                object = DeskStoredCommitment(
                    entity: try Self.entityDescription(
                        named: DeskManagedObjectModel.commitmentEntityName,
                        in: context
                    ),
                    insertInto: context
                )
                context.assign(object, to: store)
            }

            Self.apply(commitment, to: object)
            try context.save()
        }
    }

    public func fetchCommitments() async throws -> [Commitment] {
        let store = try persistentStore(for: .privateICloud)

        return try await performBackgroundTask { context in
            let request = NSFetchRequest<DeskStoredCommitment>(
                entityName: DeskManagedObjectModel.commitmentEntityName
            )
            request.affectedStores = [store]
            request.sortDescriptors = [
                NSSortDescriptor(key: "updatedAt", ascending: false),
                NSSortDescriptor(key: "createdAt", ascending: false)
            ]
            return try context.fetch(request).map(Self.commitment(from:))
        }
    }

    public func recordCount(
        for record: DeskPersistentRecordKind,
        in storeKind: DeskStoreKind
    ) async throws -> Int {
        try DeskStoreRoutingPolicy.validate(record: record, destination: storeKind)
        let store = try persistentStore(for: storeKind)

        return try await performBackgroundTask { context in
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: record.entityName)
            request.affectedStores = [store]
            return try context.count(for: request)
        }
    }

    private func persistentStore(for kind: DeskStoreKind) throws -> NSPersistentStore {
        guard let store = container.persistentStoreCoordinator.persistentStores.first(where: {
            $0.configurationName == kind.configurationName
        }) else {
            throw DeskPersistenceError.storeNotLoaded(kind)
        }
        return store
    }

    private func performBackgroundTask<Result: Sendable>(
        _ operation: @escaping (NSManagedObjectContext) throws -> Result
    ) async throws -> Result {
        try await withCheckedThrowingContinuation { continuation in
            container.performBackgroundTask { context in
                context.mergePolicy = NSMergePolicy(
                    merge: .mergeByPropertyObjectTrumpMergePolicyType
                )
                context.transactionAuthor = "DeskPersistence"
                do {
                    continuation.resume(returning: try operation(context))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private static func entityDescription(
        named name: String,
        in context: NSManagedObjectContext
    ) throws -> NSEntityDescription {
        guard let entity = NSEntityDescription.entity(forEntityName: name, in: context) else {
            throw CocoaError(.persistentStoreInvalidType)
        }
        return entity
    }

    private static func apply(
        _ commitment: Commitment,
        to object: DeskStoredCommitment
    ) {
        object.id = commitment.id
        object.title = commitment.title
        object.status = commitment.status.rawValue
        object.origin = commitment.origin.rawValue
        object.detail = commitment.detail
        object.nextAction = commitment.nextAction
        object.dueDate = commitment.dueDate
        object.createdAt = commitment.createdAt
        object.updatedAt = commitment.updatedAt
        object.revision = commitment.revision
    }

    private static func matches(
        _ object: DeskStoredCommitment,
        commitment: Commitment
    ) -> Bool {
        object.id == commitment.id &&
            object.title == commitment.title &&
            object.status == commitment.status.rawValue &&
            object.origin == commitment.origin.rawValue &&
            object.detail == commitment.detail &&
            object.nextAction == commitment.nextAction &&
            object.dueDate == commitment.dueDate &&
            object.createdAt == commitment.createdAt &&
            object.updatedAt == commitment.updatedAt
    }

    private static func commitment(from object: DeskStoredCommitment) throws -> Commitment {
        guard
            let id = object.id,
            let title = object.title,
            let statusValue = object.status,
            let status = CommitmentStatus(rawValue: statusValue),
            let originValue = object.origin,
            let origin = RecordOrigin(rawValue: originValue),
            origin == .manual,
            let createdAt = object.createdAt
        else {
            throw DeskPersistenceError.invalidStoredCommitment
        }

        return try Commitment(
            id: id,
            title: title,
            status: status,
            origin: origin,
            detail: object.detail,
            nextAction: object.nextAction,
            dueDate: object.dueDate,
            createdAt: createdAt,
            updatedAt: object.updatedAt ?? createdAt,
            revision: object.revision
        )
    }

    private static func makeStoreDescriptions(
        configuration: DeskPersistenceConfiguration
    ) -> [NSPersistentStoreDescription] {
        let cloud = NSPersistentStoreDescription(
            url: configuration.storeDirectory.appendingPathComponent("DeskCloud.sqlite")
        )
        cloud.type = configuration.storeType
        cloud.configuration = DeskManagedObjectModel.cloudConfiguration
        cloud.shouldAddStoreAsynchronously = true
        cloud.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        cloud.setOption(
            true as NSNumber,
            forKey: NSMigratePersistentStoresAutomaticallyOption
        )
        cloud.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)

        if configuration.storeType == NSSQLiteStoreType,
           let identifier = configuration.cloudKitContainerIdentifier {
            cloud.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
                containerIdentifier: identifier
            )
            cloud.setOption(
                true as NSNumber,
                forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey
            )
        }

        let local = NSPersistentStoreDescription(
            url: configuration.storeDirectory.appendingPathComponent("DeskLocal.sqlite")
        )
        local.type = configuration.storeType
        local.configuration = DeskManagedObjectModel.localConfiguration
        local.shouldAddStoreAsynchronously = true

        if configuration.includeMacLocalStore {
            return [cloud, local]
        }
        return [cloud]
    }
}

private final class StoreLoadAccumulator: @unchecked Sendable {
    private let lock = NSLock()
    private var remainingStoreCount: Int
    private var firstError: Error?
    private var continuation: CheckedContinuation<Void, Error>?

    init(
        expectedStoreCount: Int,
        continuation: CheckedContinuation<Void, Error>
    ) {
        remainingStoreCount = expectedStoreCount
        self.continuation = continuation
    }

    func record(error: Error?) {
        lock.lock()
        if firstError == nil {
            firstError = error
        }
        remainingStoreCount -= 1

        guard remainingStoreCount == 0, let continuation else {
            lock.unlock()
            return
        }

        self.continuation = nil
        let firstError = firstError
        lock.unlock()

        if let firstError {
            continuation.resume(throwing: firstError)
        } else {
            continuation.resume()
        }
    }
}
