# Milestone 0–2 Issue Sequence

Each issue advances one end-to-end behavior. Do not scaffold Gmail/model/research work early.

## M0-01: Repository and shared Swift package

Create the Xcode project, iOS/macOS targets, `DeskCore` package, tests, secret-safe ignores, example configuration, and CI that builds/tests without personal entitlements.

**Done:** a clean checkout runs domain tests with no personal identifier or secret.

## M0-02: Two-store persistence

Configure a CloudKit-backed Core Data store and a Mac-local store. Implement structural store routing and local-only rejection.

**Done:** persistence tests prove local-only records cannot enter the CloudKit-backed store.

## M0-03: Commitment sync proof

Create/edit/complete one manual commitment on phone and Mac with visible sync events.

**Done:** offline changes converge without duplication and delay/failure is visible.

## M1-01: Deterministic Today policy

Implement typed candidate input, ranking, limits, ambiguity rejection, and freshness behavior.

**Done:** fixtures enforce three must-do, three replies, two repairs, and no stale all-clear.

## M1-02: Today interface

Build the selected visual direction for iPhone and Mac, evidence disclosure, manual capture, and completion/defer actions.

**Done:** the same core workflow is accessible and readable at both sizes.

## M1-03: EventKit and local reminder

Read selected calendars, show permission/freshness, and schedule a privacy-safe local reminder.

**Done:** calendar denial and stale data remain explicit; no calendar mutation exists.

## M1-04: Five-day pilot

Use manual Today for five workdays and record ranking/UI friction.

**Done:** proceed/revise decision is documented.

## M2-01: Photos import and managed copy

Import via PhotosPicker, preserve asset identity, checksum an immutable copy, and synchronize a selected CloudKit asset.

**Done:** one phone import appears once on Mac and Desk never alters Photos.

## M2-02: VisionKit scanner and archive session

Add rapid multi-page capture, inherited metadata, order, and interruption recovery.

**Done:** a ten-page session survives interruption with exact order.

## M2-03: Vision OCR and corrections

Store immutable OCR runs and separate transcription revisions.

**Done:** correction never mutates OCR and uncertain pages enter Review.

## M2-04: Real archive pilot

Measure capture speed, metadata friction, OCR burden, and sync behavior in one session.

**Done:** proceed/revise decision is documented before Gmail extraction work.

