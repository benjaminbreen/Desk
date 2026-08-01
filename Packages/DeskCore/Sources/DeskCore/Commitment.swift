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
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        status: CommitmentStatus = .confirmed,
        origin: RecordOrigin,
        evidence: [EvidenceLink] = [],
        createdAt: Date = Date()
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
        self.createdAt = createdAt
    }
}

public enum DomainValidationError: Error, Equatable, Sendable {
    case emptyTitle
    case derivedRecordRequiresEvidence
}

