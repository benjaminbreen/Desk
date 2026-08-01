import Foundation

public enum SourceKind: String, Codable, CaseIterable, Sendable {
    case manualStatement
    case note
    case externalEvidence
}

/// A minimal evidence source independent of any persistence technology.
public struct Source: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var kind: SourceKind
    public var title: String
    public var capturedAt: Date
    public var capabilities: PrivacyCapabilities

    public init(
        id: UUID = UUID(),
        kind: SourceKind,
        title: String,
        capturedAt: Date = Date(),
        capabilities: PrivacyCapabilities = .failClosed
    ) throws {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else {
            throw DomainValidationError.emptyTitle
        }

        self.id = id
        self.kind = kind
        self.title = normalizedTitle
        self.capturedAt = capturedAt
        self.capabilities = capabilities
    }
}

