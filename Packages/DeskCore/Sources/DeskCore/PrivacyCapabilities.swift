import Foundation

/// Whether a record is eligible to leave the device that created it.
public enum SyncScope: String, Codable, CaseIterable, Sendable {
    case localOnly
    case privateICloud
}

/// Independent permissions for synchronization, hosted research, and export.
/// Missing policy must use ``failClosed`` rather than assuming permission.
public struct PrivacyCapabilities: Codable, Equatable, Sendable {
    public var syncScope: SyncScope
    public var hostedResearchAllowed: Bool
    public var exportAllowed: Bool

    public init(
        syncScope: SyncScope,
        hostedResearchAllowed: Bool,
        exportAllowed: Bool
    ) {
        self.syncScope = syncScope
        self.hostedResearchAllowed = hostedResearchAllowed
        self.exportAllowed = exportAllowed
    }

    public static let failClosed = PrivacyCapabilities(
        syncScope: .localOnly,
        hostedResearchAllowed: false,
        exportAllowed: false
    )
}

