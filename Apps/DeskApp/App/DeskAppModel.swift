import DeskCore
import DeskPersistence
import Combine
import Foundation

@MainActor
final class DeskAppModel: ObservableObject {
    enum Phase: Equatable {
        case starting
        case ready
        case failed(String)
    }

    struct AlertMessage: Identifiable, Equatable {
        let id = UUID()
        let title: String
        let message: String
    }

    @Published private(set) var phase: Phase = .starting
    @Published private(set) var commitments: [Commitment] = []
    @Published private(set) var todayCommitmentIDs: [Commitment.ID] = []
    @Published private(set) var busyCommitmentIDs: Set<Commitment.ID> = []
    @Published private(set) var isSaving = false
    @Published private(set) var lastSavedAt: Date?
    @Published var alertMessage: AlertMessage?

    private var coordinator: DeskPersistenceCoordinator?
    private var hasStarted = false

    var activeCommitments: [Commitment] {
        commitments.filter { $0.status.isActive }
    }

    var completedCommitments: [Commitment] {
        commitments.filter { $0.status == .completed }
    }

    var todayCommitments: [Commitment] {
        let records = Dictionary(uniqueKeysWithValues: commitments.map { ($0.id, $0) })
        return todayCommitmentIDs.compactMap { records[$0] }
    }

    func startIfNeeded() async {
        guard !hasStarted else { return }
        hasStarted = true
        phase = .starting

        do {
            let coordinator = try Self.makeCoordinator()
            try await coordinator.loadPersistentStores()
            self.coordinator = coordinator
            try await refresh(resetToday: true)
            phase = .ready
        } catch {
            phase = .failed(Self.readableMessage(for: error))
        }
    }

    func retry() async {
        hasStarted = false
        coordinator = nil
        await startIfNeeded()
    }

    @discardableResult
    func createCommitment(
        title: String,
        status: CommitmentStatus,
        detail: String?,
        nextAction: String?,
        dueDate: Date?
    ) async -> Bool {
        guard let coordinator else { return false }
        isSaving = true
        defer { isSaving = false }

        do {
            let commitment = try Commitment(
                title: title,
                status: status,
                origin: .manual,
                detail: detail,
                nextAction: nextAction,
                dueDate: dueDate
            )
            try await coordinator.saveManualCommitment(commitment)
            if todayCommitmentIDs.count < todayLimit, commitment.status.isActive {
                todayCommitmentIDs.append(commitment.id)
            }
            try await refresh()
            lastSavedAt = Date()
            return true
        } catch {
            present(error, title: "Couldn’t add commitment")
            return false
        }
    }

    @discardableResult
    func reviseCommitment(
        _ commitment: Commitment,
        title: String,
        status: CommitmentStatus,
        detail: String?,
        nextAction: String?,
        dueDate: Date?
    ) async -> Bool {
        guard let coordinator else { return false }
        busyCommitmentIDs.insert(commitment.id)
        defer { busyCommitmentIDs.remove(commitment.id) }

        do {
            let revision = try commitment.revised(
                title: title,
                status: status,
                detail: detail,
                nextAction: nextAction,
                dueDate: dueDate
            )
            try await coordinator.saveManualCommitment(revision)
            try await refresh()
            lastSavedAt = Date()
            return true
        } catch {
            present(error, title: "Couldn’t save changes")
            return false
        }
    }

    func markCompleted(_ commitment: Commitment) async {
        await changeStatus(of: commitment, to: .completed)
    }

    func reopen(_ commitment: Commitment) async {
        await changeStatus(of: commitment, to: .confirmed)
    }

    func applyTodayLimit(_ requestedLimit: Int) {
        let limit = min(max(requestedLimit, 1), 5)
        let activeIDs = activeCommitments.map(\.id)
        let retained = todayCommitmentIDs.filter { activeIDs.contains($0) }
        let additions = activeIDs.filter { !retained.contains($0) }
        todayCommitmentIDs = Array((retained + additions).prefix(limit))
    }

    private func changeStatus(
        of commitment: Commitment,
        to status: CommitmentStatus
    ) async {
        guard let coordinator else { return }
        busyCommitmentIDs.insert(commitment.id)
        defer { busyCommitmentIDs.remove(commitment.id) }

        do {
            let revision = try commitment.marking(status)
            try await coordinator.saveManualCommitment(revision)
            try await refresh()
            lastSavedAt = Date()
        } catch {
            present(error, title: "Couldn’t update commitment")
        }
    }

    private func refresh(resetToday: Bool = false) async throws {
        guard let coordinator else { return }
        commitments = try await coordinator.fetchCommitments().sorted(by: Self.sortCommitments)

        if resetToday {
            todayCommitmentIDs = Array(
                commitments.filter { $0.status.isActive }.prefix(todayLimit).map(\.id)
            )
        }
    }

    private var todayLimit: Int {
        let stored = UserDefaults.standard.integer(forKey: DeskPreferenceKey.todayLimit)
        return stored == 0 ? 3 : min(max(stored, 1), 5)
    }

    private func present(_ error: Error, title: String) {
        alertMessage = AlertMessage(title: title, message: Self.readableMessage(for: error))
    }

    private static func makeCoordinator() throws -> DeskPersistenceCoordinator {
        guard let applicationSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw CocoaError(.fileNoSuchFile)
        }

        let directory = applicationSupport.appendingPathComponent("Desk", isDirectory: true)
        return try DeskPersistenceCoordinator(
            configuration: DeskPersistenceConfiguration(storeDirectory: directory)
        )
    }

    private static func sortCommitments(_ lhs: Commitment, _ rhs: Commitment) -> Bool {
        if lhs.status.isActive != rhs.status.isActive {
            return lhs.status.isActive
        }
        switch (lhs.dueDate, rhs.dueDate) {
        case let (left?, right?) where left != right:
            return left < right
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        default:
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    private static func readableMessage(for error: Error) -> String {
        switch error {
        case DeskPersistenceError.staleRevision:
            "A newer edit is already stored. Reload Desk and try again."
        case DeskPersistenceError.invalidStoredCommitment:
            "Desk found a damaged local record and stopped rather than hiding it."
        case DeskPersistenceError.storeNotLoaded:
            "The local store is unavailable. Your existing records were not changed."
        default:
            error.localizedDescription
        }
    }
}
