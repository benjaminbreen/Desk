import XCTest
@testable import DeskCore

final class DeskCoreTests: XCTestCase {
    func testManualCommitmentMayExistWithoutEvidence() throws {
        let commitment = try Commitment(title: "Send revised budget", origin: .manual)

        XCTAssertEqual(commitment.title, "Send revised budget")
        XCTAssertEqual(commitment.status, .confirmed)
        XCTAssertTrue(commitment.evidence.isEmpty)
    }

    func testDerivedCommitmentRequiresEvidence() {
        XCTAssertThrowsError(
            try Commitment(title: "Reply to message", origin: .derived)
        ) { error in
            XCTAssertEqual(error as? DomainValidationError, .derivedRecordRequiresEvidence)
        }
    }

    func testDerivedCommitmentAcceptsSourceEvidence() throws {
        let source = try Source(kind: .externalEvidence, title: "Synthetic source")
        let link = EvidenceLink(sourceID: source.id, excerpt: "Please reply by Friday.")

        let commitment = try Commitment(
            title: "Reply by Friday",
            origin: .derived,
            evidence: [link]
        )

        XCTAssertEqual(commitment.evidence, [link])
    }

    func testTitlesAreTrimmedAndCannotBeEmpty() throws {
        let commitment = try Commitment(title: "  Review notes\n", origin: .manual)
        XCTAssertEqual(commitment.title, "Review notes")

        XCTAssertThrowsError(try Source(kind: .note, title: " \n ")) { error in
            XCTAssertEqual(error as? DomainValidationError, .emptyTitle)
        }
    }

    func testPrivacyCapabilitiesFailClosed() {
        XCTAssertEqual(PrivacyCapabilities.failClosed.syncScope, .localOnly)
        XCTAssertFalse(PrivacyCapabilities.failClosed.hostedResearchAllowed)
        XCTAssertFalse(PrivacyCapabilities.failClosed.exportAllowed)
    }

    func testRevisionPreservesIdentityAndIncrementsVersion() throws {
        let createdAt = Date(timeIntervalSince1970: 100)
        let updatedAt = Date(timeIntervalSince1970: 200)
        let original = try Commitment(
            title: "Draft the note",
            origin: .manual,
            detail: "  Context for the work  ",
            createdAt: createdAt
        )

        let revision = try original.revised(
            title: "Draft the revised note",
            status: .inProgress,
            detail: "Updated context",
            nextAction: "Write the opening paragraph",
            dueDate: nil,
            at: updatedAt
        )

        XCTAssertEqual(revision.id, original.id)
        XCTAssertEqual(revision.createdAt, createdAt)
        XCTAssertEqual(revision.updatedAt, updatedAt)
        XCTAssertEqual(revision.revision, 1)
        XCTAssertEqual(revision.status, .inProgress)
        XCTAssertEqual(original.detail, "Context for the work")
    }
}
