# Data Model

## 1. Two persistent stores

Desk uses one Core Data model configured with two stores.

### Private CloudKit-backed store

Contains records needed on both iPhone and Mac:

- sources and evidence links;
- commitments and user state;
- capture/archive metadata;
- OCR excerpts or full OCR for selected captures;
- transcription revisions;
- ideas, editorial selections, feedback, settings, source cursors, and freshness summaries;
- metadata for managed CloudKit assets.

### Mac-local store

Never mirrors to CloudKit:

- Gmail messages/bodies and bounded thread cache;
- OAuth/account processing state (tokens remain in Keychain);
- local search indexes and embeddings;
- extraction inputs and intermediate model output;
- detailed diagnostic traces and transient jobs.

Records crossing from the local to cloud-backed store are explicit derived projections. They do not share managed-object identity with the local Gmail source.

## 2. Common fields

Synchronized entities use UUID identifiers, UTC timestamps, an integer revision, optional deletion tombstone, creating device identifier, and a user/generated origin. Do not add `user_id`: the private CloudKit database and single-user application define ownership.

Every source has independent capabilities:

- `syncScope`: `localOnly` or `privateICloud`;
- `hostedResearchAllowed`: Boolean;
- `exportAllowed`: Boolean;

## 3. Minimal entities

### `Source`

Evidence such as a Gmail thread projection, calendar event, Photos item, archive page, screenshot, webpage, note, or manual statement.

Important fields: kind, title, occurred/captured time, external identifier, deep link, Photos identifier, checksum, availability, rights, repository metadata, and capabilities.

### `ManagedAsset`

An immutable file copy associated with a source. It records checksum, MIME type, byte size, dimensions/pages, role, local URL bookmark/path reference, CloudKit asset state, and derivative parent. CloudKit download staging files are moved into the application container before use.

### `EvidenceLink`

Connects a source to a commitment, idea, or other derived record. It may include message ID, page number, OCR range, bounding box, or a short privacy-safe excerpt. Derived user-facing records require at least one evidence link unless `origin == manual`.

### `Commitment`

Fields: title, status, certainty, responsible party, explicit/inferred date semantics, urgency, importance, next action, repair action, waiting/follow-up state, project, manual/extracted origin, Gmail account/thread identity, and evidence.

Only confirmed, in-progress, or waiting user responsibilities may enter Today. Suggested/ambiguous records remain in Review.

### `Capture`

Represents one imported photo, screenshot, scan, or note. It links the Photos item where available, managed assets, OCR runs, transcription revisions, classification, project, review state, and archive session.

### `ArchiveSession`

Groups ordered captures and inherited repository, collection, series, box, folder, call number, date range, rights, project, and notes. Retakes remain linked; selecting a preferred image is reversible.

### `OCRRun` and `TranscriptionRevision`

An OCR run records engine/version, text, blocks/bounds, confidence summary, and status. A correction is a separate numbered revision and never mutates the OCR record.

### `Feedback`

Stores compact user judgment such as correct, wrong date, not mine, already done, does not need reply, wrong project, duplicate, or too noisy. It retains the policy/model version that produced the reviewed suggestion.

### `AccountFreshness`

Records account/source, state, last successful fetch, coverage window, last error category, and whether results may be incomplete. Today uses this record directly.

### `Idea`

A specific research/editorial premise linked to saved sources. Fields include premise, likely format, next action, evidence strength, novelty/duplicate relationship, status (`candidate`, `develop`, `hold`, `used`, `rejected`, `alreadyCovered`), source links, and synthesis version. Do not create a publication pipeline or opaque aggregate score.

### `EditorialSelection`

A dated selection result with zero or one primary idea, up to two secondary ideas retained in Library, considered idea IDs, rejection/hold reasons, and input freshness. It is a compact audit of selection, not a prose report.

### `SourceCursor`

Tracks selected Photos collection identifiers and seen asset checksums, HN favorites pagination/seen item IDs, published-post index state, and last successful reconciliation. Cursor failure never deletes sources.

## 4. Today is a projection

Today is not a persistent report entity. `TodaySnapshot` is an in-memory, testable projection containing schedule, must-do, needs-reply, repairs, and freshness. A short-lived cache is allowed for launch performance but is never authoritative.

## 5. Conflicts and history

Core Data/CloudKit supplies synchronization history. Domain conflict rules are simple:

- explicit user status/correction wins over older generated state;
- generated analysis never reopens completed/dismissed work without new evidence;
- originals and OCR runs are append-only;
- duplicate imports use operation ID and checksum;
- conflicting user-authored transcription creates another revision rather than overwriting silently.

## 6. Retention

- Gmail bodies: bounded Mac-local cache, default 90 days except active commitments.
- Photos originals: governed by Photos; Desk never deletes them.
- Managed captures and OCR: retained until explicit Desk deletion, with a recoverable retention window.
- Diagnostic/model traces: short local retention.
- Derived commitments and feedback: retained while useful.

## 7. Export

An export contains selected managed files, corrected OCR, source identifiers, checksums, page order, repository/rights metadata, and a manifest. Export requires `exportAllowed`; archival rights are evaluated separately from technical capability.
