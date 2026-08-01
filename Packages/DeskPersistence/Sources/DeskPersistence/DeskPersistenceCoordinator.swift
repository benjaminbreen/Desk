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
            let object = DeskStoredCommitment(
                entity: try Self.entityDescription(
                    named: DeskManagedObjectModel.commitmentEntityName,
                    in: context
                ),
                insertInto: context
            )
            object.id = commitment.id
            object.title = commitment.title
            object.status = commitment.status.rawValue
            object.origin = commitment.origin.rawValue
            object.createdAt = commitment.createdAt
            context.assign(object, to: store)
            try context.save()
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
