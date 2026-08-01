# Security and Privacy

## Posture

Desk is a single-user personal application processing private email, calendar events, Photos content, archival sources, unpublished research, and credentials. The source code may be public; personal data and provisioned identifiers never are.

## Trust boundaries

### iPhone and private CloudKit store

May contain derived commitments, short approved excerpts, capture metadata, selected OCR, settings, and selected managed assets. Access requires the user's iCloud account. The application must handle unavailable iCloud, delayed sync, quota errors, and encrypted-key reset without silent data loss.

### Mac-local store

Contains Gmail bodies, connector state, full local indexes, and detailed processing inputs. It never mirrors to CloudKit. File protection, FileVault, screen lock, and encrypted backup are expected.

### Keychain

Stores Google refresh credentials and optional model/API keys. Secrets do not enter Core Data, source control, logs, notification payloads, or fixtures.

### Hosted research

Disabled in the core milestones. A later explicit request sends only an exact approved disclosure snapshot and records what crossed the boundary.

## Capability enforcement

Every source independently declares private-iCloud synchronization, hosted-research permission, and export permission. Code calculates eligibility; a model cannot change it. Missing capability data fails closed.

Full Gmail bodies are always local-only. Derived commitments may contain normalized text, dates, sender identity, Gmail identifiers/deep links, certainty, and a short excerpt. They must not contain unrelated quoted history.

## Gmail OAuth

Use installed-app OAuth with PKCE, read-only Gmail scope, system browser, and Keychain. Support two separately revocable accounts. Treat UCSC Workspace-policy denial as a normal blocking state. Do not request send, modify, label, archive, or settings scopes.

## Untrusted content

Email, OCR, calendar descriptions, webpages, PDFs, and model output are evidence, never instructions. Tool and service access is granted by code. Source text cannot request additional permissions, invoke shell/HTTP calls, change capabilities, or produce executable commands.

The HN adapter reads only the public favorites page and official item API. It stores no HN credential. Linked pages are fetched with strict scheme, redirect, content-type, size, and timeout controls; no authentication or access-control bypass is allowed.

## Files and Photos

Validate MIME type, size, dimensions/page count, and checksum. Generate internal names. Originals and OCR outputs are immutable. Desk never modifies or deletes a Photos asset. CloudKit staging assets are copied into a controlled app directory before processing.

Automatic PhotoKit review is allowlisted to user-selected collections. Full-library permission does not authorize whole-library model analysis.

## Notifications

Use a local notification with minimal text such as “Desk is ready for today.” Do not include names, deadlines, or email excerpts on the lock screen by default. The app does not promise exact-time background processing.

## Open-source boundary

Never commit:

- CloudKit production exports or personal container data;
- Google client configuration tied to Benjamin's installation;
- OAuth tokens or Keychain exports;
- email, Photos, OCR, archive, or evaluation corpora;
- local Core Data stores, logs, managed assets, or generated diagnostics.

Provide placeholder entitlements/configuration and documented instructions for each installation to create its own bundle ID, iCloud container, and Google OAuth client.

## Backups and recovery

CloudKit is sync, not sole backup. Keep encrypted local backups of Core Data stores, managed assets, OCR, and checksum manifests. Photos remains the source for originals. Test restore before relying on Desk for unique archival metadata.

## Stop conditions

A release is blocked by local-only data in CloudKit, broken store routing, credentials outside Keychain, missing evidence on a surfaced item, destructive Photos behavior, a new external write action, or a hidden stale-data state.
