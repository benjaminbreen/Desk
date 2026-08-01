import CoreData
import DeskCore
import XCTest
@testable import DeskPersistence

final class DeskPersistenceTests: XCTestCase {
    func testModelStructurallySeparatesCloudAndLocalEntities() {
        let model = DeskManagedObjectModel.make()

        let cloudEntities = Set(
            model.entities(forConfigurationName: DeskManagedObjectModel.cloudConfiguration)?
                .compactMap(\.name) ?? []
        )
        let localEntities = Set(
            model.entities(forConfigurationName: DeskManagedObjectModel.localConfiguration)?
                .compactMap(\.name) ?? []
        )

        XCTAssertEqual(cloudEntities, ["Source", "EvidenceLink", "Commitment"])
        XCTAssertEqual(localEntities, ["LocalOnlyRecord"])
        XCTAssertTrue(cloudEntities.isDisjoint(with: localEntities))
    }

    func testCloudKitOptionsApplyOnlyToCloudDescription() throws {
        let configuration = DeskPersistenceConfiguration(
            storeDirectory: FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString, isDirectory: true),
            cloudKitContainerIdentifier: "iCloud.com.example.Desk"
        )
        let coordinator = try DeskPersistenceCoordinator(configuration: configuration)

        let cloud = try XCTUnwrap(
            coordinator.container.persistentStoreDescriptions.first {
                $0.configuration == DeskManagedObjectModel.cloudConfiguration
            }
        )
        let local = try XCTUnwrap(
            coordinator.container.persistentStoreDescriptions.first {
                $0.configuration == DeskManagedObjectModel.localConfiguration
            }
        )

        XCTAssertEqual(
            cloud.cloudKitContainerOptions?.containerIdentifier,
            "iCloud.com.example.Desk"
        )
        XCTAssertNil(local.cloudKitContainerOptions)
    }

    func testLoadsExactlyOneStoreForEachConfiguration() async throws {
        let coordinator = try makeInMemoryCoordinator()
        try await coordinator.loadPersistentStores()

        XCTAssertEqual(coordinator.loadedStoreKinds, [.privateICloud, .macLocal])
        XCTAssertEqual(coordinator.container.persistentStoreCoordinator.persistentStores.count, 2)
    }

    func testPhoneProfileDoesNotLoadMacLocalStore() async throws {
        let coordinator = try DeskPersistenceCoordinator(
            configuration: .inMemory(includeMacLocalStore: false)
        )
        try await coordinator.loadPersistentStores()

        XCTAssertEqual(coordinator.loadedStoreKinds, [.privateICloud])

        do {
            try await coordinator.saveLocalOnlyRecord(LocalOnlyRecord(payload: "not for phone"))
            XCTFail("Expected the absent Mac-local store to reject the write")
        } catch {
            XCTAssertEqual(error as? DeskPersistenceError, .storeNotLoaded(.macLocal))
        }
    }

    func testLocalOnlyRecordWritesToLocalStore() async throws {
        let coordinator = try makeInMemoryCoordinator()
        try await coordinator.loadPersistentStores()

        try await coordinator.saveLocalOnlyRecord(
            LocalOnlyRecord(payload: "synthetic local-only fixture")
        )

        let count = try await coordinator.recordCount(for: .localOnlyRecord, in: .macLocal)
        XCTAssertEqual(count, 1)
    }

    func testLocalOnlyRecordIsRejectedFromCloudStore() async throws {
        let coordinator = try makeInMemoryCoordinator()
        try await coordinator.loadPersistentStores()

        do {
            try await coordinator.saveLocalOnlyRecord(
                LocalOnlyRecord(payload: "must remain local"),
                destination: .privateICloud
            )
            XCTFail("Expected cloud routing to be rejected")
        } catch {
            XCTAssertEqual(
                error as? DeskPersistenceError,
                .recordRequiresStore(record: .localOnlyRecord, required: .macLocal)
            )
        }

        let count = try await coordinator.recordCount(for: .localOnlyRecord, in: .macLocal)
        XCTAssertEqual(count, 0)
    }

    func testManualCommitmentWritesToCloudConfiguration() async throws {
        let coordinator = try makeInMemoryCoordinator()
        try await coordinator.loadPersistentStores()
        let commitment = try Commitment(title: "Synthetic commitment", origin: .manual)

        try await coordinator.saveManualCommitment(commitment)

        let count = try await coordinator.recordCount(for: .commitment, in: .privateICloud)
        XCTAssertEqual(count, 1)
    }

    func testSQLiteStoresPersistRecordsInTheirSeparateConfigurations() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("DeskPersistenceTests-\(UUID().uuidString)", isDirectory: true)
        let configuration = DeskPersistenceConfiguration(storeDirectory: directory)
        let writer = try DeskPersistenceCoordinator(configuration: configuration)
        try await writer.loadPersistentStores()

        try await writer.saveLocalOnlyRecord(LocalOnlyRecord(payload: "local boundary"))
        try await writer.saveManualCommitment(
            Commitment(title: "Cloud-bound projection", origin: .manual)
        )

        XCTAssertTrue(
            FileManager.default.fileExists(
                atPath: directory.appendingPathComponent("DeskCloud.sqlite").path
            )
        )
        XCTAssertTrue(
            FileManager.default.fileExists(
                atPath: directory.appendingPathComponent("DeskLocal.sqlite").path
            )
        )

        let reader = try DeskPersistenceCoordinator(configuration: configuration)
        try await reader.loadPersistentStores()
        let localCount = try await reader.recordCount(for: .localOnlyRecord, in: .macLocal)
        let commitmentCount = try await reader.recordCount(for: .commitment, in: .privateICloud)

        XCTAssertEqual(localCount, 1)
        XCTAssertEqual(commitmentCount, 1)
    }

    private func makeInMemoryCoordinator() throws -> DeskPersistenceCoordinator {
        try DeskPersistenceCoordinator(
            configuration: .inMemory(includeMacLocalStore: true)
        )
    }
}
