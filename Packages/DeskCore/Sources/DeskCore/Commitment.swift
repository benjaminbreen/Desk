import Foundation

public enum RecordOrigin: String, Codable, CaseIterable, Sendable {
    case manual
    case derived
}

public enum CommitmentStatus: String, Codable, CaseIterable, Sendable {
    case suggested
    case confirmed
    case inProgress
    case waiting
    case completed
    case dismissed

    public var isActive: Bool {
        switch self {
        case .confirmed, .inProgress, .waiting:
            true
        case .suggested, .completed, .dismissed:
            false
        }
    }
}

/// The provenance edge from a derived record back to source evidence.
public struct EvidenceLink: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let sourceID: Source.ID
    public var excerpt: String?

    public init(id: UUID = UUID(), sourceID: Source.ID, excerpt: String? = nil) {
        self.id = id
        self.sourceID = sourceID
        self.excerpt = excerpt
    }
}

/// The smallest domain record required for the later manual synchronization proof.
public struct Commitment: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var status: CommitmentStatus
    public let origin: RecordOrigin
    public private(set) var evidence: [EvidenceLink]
    public var detail: String?
    public var nextAction: String?
    public var dueDate: Date?
    public let createdAt: Date
    public let updatedAt: Date
    public let revision: Int64

    public init(
        id: UUID = UUID(),
        title: String,
        status: CommitmentStatus = .confirmed,
        origin: RecordOrigin,
        evidence: [EvidenceLink] = [],
        detail: String? = nil,
        nextAction: String? = nil,
        dueDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        revision: Int64 = 0
    ) throws {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else {
            throw DomainValidationError.emptyTitle
        }
        guard origin == .manual || !evidence.isEmpty else {
            throw DomainValidationError.derivedRecordRequiresEvidence
        }

        self.id = id
        self.title = normalizedTitle
        self.status = status
        self.origin = origin
        self.evidence = evidence
        self.detail = Self.normalizedOptional(detail)
        self.nextAction = Self.normalizedOptional(nextAction)
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.revision = revision
    }

    public func revised(
        title: String,
        status: CommitmentStatus,
        detail: String?,
        nextAction: String?,
        dueDate: Date?,
        at updateDate: Date = Date()
    ) throws -> Commitment {
        try Commitment(
            id: id,
            title: title,
            status: status,
            origin: origin,
            evidence: evidence,
            detail: detail,
            nextAction: nextAction,
            dueDate: dueDate,
            createdAt: createdAt,
            updatedAt: updateDate,
            revision: revision + 1
        )
    }

    public func marking(
        _ status: CommitmentStatus,
        at updateDate: Date = Date()
    ) throws -> Commitment {
        try revised(
            title: title,
            status: status,
            detail: detail,
            nextAction: nextAction,
            dueDate: dueDate,
            at: updateDate
        )
    }

    private static func normalizedOptional(_ value: String?) -> String? {
        guard let value else { return nil }
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? nil : normalized
    }
}

public enum DomainValidationError: Error, Equatable, Sendable {
    case emptyTitle
    case derivedRecordRequiresEvidence
}
