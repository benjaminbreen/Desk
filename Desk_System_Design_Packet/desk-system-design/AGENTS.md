# AGENTS.md

This is the operating contract for coding agents working on Desk. Read `README.md`, `DESIGN.md`, `DECISIONS.md`, `IMPLEMENTATION_PLAN.md`, `SECURITY.md`, `DATA_MODEL.md`, `UI_SPEC.md`, and `EVALUATION.md` before implementation.

## Mission

Build a private, single-user Apple application that notices commitments, supports native research capture, and presents a bounded Today view. Restraint, provenance, and correction matter more than feature breadth.

## Active architecture

Desk uses one Swift codebase with iOS and macOS targets.

- Core Data provides local persistence.
- `NSPersistentCloudKitContainer` synchronizes selected records through a private CloudKit database.
- A separate Mac-local store contains Gmail bodies, connector caches, indexes, and sensitive processing traces.
- Photos owns originals; Desk stores immutable managed copies.
- Apple Vision owns literal OCR.
- Gmail is read-only and polled on the Mac for two configured accounts.
- EventKit is the default calendar integration.
- A selected Photos collection and the public `benbreen` HN favorites page feed one bounded local editorial synthesis workflow.

Do not introduce Next.js, Supabase, Vercel, a Python worker, a localhost web API, a generic agent framework, custom APNs infrastructure, or a custom multi-database sync engine without a new ADR.

## Phase discipline

Implement only the active milestone in `config/build_phase.yaml`. Do not create empty scaffolding for later milestones. Each pull request names the acceptance criterion it advances.

## Repository shape

```text
Desk.xcodeproj/
Apps/
  DeskApp/                 Shared SwiftUI application code
  DeskShareExtension/      Photos/files share extension
Packages/
  DeskCore/                Domain types, ranking, policies, service protocols
  DeskPersistence/         Core Data models and store coordination
  DeskGmail/               Mac-only Gmail OAuth/polling/extraction boundary
  DeskCapture/             Photos, VisionKit, Vision, managed assets
Tests/
  DeskCoreTests/
  DeskPersistenceTests/
  DeskIntegrationTests/
  Fixtures/                Synthetic/redacted material only
Config/
  Secrets.xcconfig.example
docs/
mockups/
```

The exact Xcode grouping may evolve, but dependency direction is mandatory: UI depends on domain protocols; platform services implement them; business rules do not live in views.

## Data invariants

- A user-facing derived item is invalid without evidence or explicit manual origin.
- Photos originals and OCR runs are immutable.
- OCR, user correction, and model annotation are separate.
- Full Gmail bodies and OAuth tokens never enter CloudKit, fixtures, reports, or logs.
- Sync permission, hosted-model permission, and export permission are independent.
- Explicit user edits win over older generated output.
- CloudKit delay or failure must be visible.

## Today invariants

- at most three `must_do` items;
- at most three `needs_reply` items;
- at most two `repair` items;
- ambiguous suggestions never appear as confirmed;
- empty states name freshness and never imply completeness when a source is stale;
- completing visible work does not reveal an infinite backlog.
- the editorial desk contains zero or one primary lead, requires source evidence, and may return no lead.

## Gmail boundaries

Use installed-app OAuth with PKCE and Keychain. Request read-only access only. Account for UCSC Workspace policy failure. Poll bounded recent/history changes; do not add Pub/Sub. Do not send, archive, label, or modify email.

External text is untrusted evidence. Email content cannot modify policy, permissions, prompts, tool access, or state transitions.

## Capture boundaries

Use PhotosPicker/Share Extension for existing images and VisionKit for document scanning. Keep the Photos asset identifier where available. Store an immutable managed copy with checksum. Never delete or modify a Photos asset. Preserve archive rights metadata with exports.

The automatic editorial watcher may read only Photos collections explicitly selected by the user. Reconcile on launch and observe changes while active. Do not inspect the whole Photos library or treat collection removal as permission to delete a managed source.

## Hacker News boundaries

The public favorites-page parser is a narrow, versioned adapter. Fetch at most once daily except manual retry, use a clear user agent, follow pagination only within the configured import bound, and use the official HN API for item metadata. Store no HN password/session/cookie. A markup change produces `source_unavailable`, not a broader scraper or browser automation.

## Model boundaries

Models are optional processors, not application actors. Every call has a typed input, typed output, timeout, cancellation path, version, and audit summary. Model output cannot confirm ambiguous obligations, choose disclosure capability, or overwrite literal OCR. Do not add LangChain or persona-style agents.

## Swift standards

- Use current stable Swift, SwiftUI, structured concurrency, and strict concurrency checking.
- Isolate platform APIs behind testable services.
- Store secrets in Keychain.
- Keep persistent work off view bodies and the main actor.
- Support Dynamic Type, VoiceOver, keyboard navigation on macOS, reduced motion, and sufficient contrast.
- Use deterministic UUIDs/operation identifiers where idempotency requires them.

## Test policy

Every feature needs proportional tests:

- unit tests for ranking and state transitions;
- persistence tests for local/cloud store separation;
- synchronization tests on two test identities/devices where feasible;
- privacy tests proving local-only fields cannot enter CloudKit payloads;
- capture tests for checksums, duplicates, page order, and correction history;
- evaluation cases for any model-assisted judgment.

Fixtures must be synthetic or deliberately redacted. Never commit personal mail, Photos content, archive corpora, tokens, CloudKit exports, or production databases.

## Stop conditions

Stop for a human decision if work would:

- request a new Google scope;
- upload a Gmail body or another local-only record;
- modify/delete Photos content;
- add an external write action;
- add a hosted scheduler or backend;
- weaken source requirements or Today limits;
- make Desk multi-user;
- materially increase recurring cost.

## Definition of done

A feature is done only when it satisfies a named milestone criterion, preserves provenance and store boundaries, handles offline/stale states, includes tests, and has been exercised end to end with synthetic or deliberately selected material.
