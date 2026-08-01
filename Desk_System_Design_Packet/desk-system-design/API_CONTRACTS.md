# Internal Service Contracts

Desk has no public HTTP API. Interfaces are Swift protocols between the shared domain layer and platform-specific services.

## `PersistenceService`

- fetch/save sources, commitments, captures, sessions, and feedback;
- choose the correct Core Data store from entity and `syncScope`;
- reject local-only fields in cloud-backed entities;
- expose persistent-history and CloudKit import/export state;
- make writes idempotent by operation identifier.

## `TodayService`

Input: local date/timezone, confirmed commitments, reply projections, repairs, selected EventKit events, and freshness records.

Output: a `TodaySnapshot` with at most three must-do, three reply, and two repair items. Every item includes rationale, smallest next action, certainty, and evidence/manual origin. Ambiguous items are rejected from confirmed sections.

## `CaptureService`

- import selected Photos/Share Extension items;
- create immutable managed copies and checksums;
- preserve Photos identifiers where available;
- create/append archive sessions and ordered pages;
- queue Apple Vision OCR;
- never modify or delete Photos assets.

## `OCRService`

Input: managed asset identifier and language hints. Output: immutable versioned OCR blocks/text/confidence/status. Corrections go through `TranscriptionService` and create new revisions.

## `GmailAccountService`

- authorize/revoke an installed-app OAuth account using PKCE;
- store refresh credentials in Keychain;
- report account identity, authorization state, and Workspace-policy errors;
- never expose tokens to UI records or logs.

## `GmailSyncService`

- poll two configured accounts for bounded recent/history changes;
- store message bodies in the Mac-local store only;
- apply deterministic candidate filtering before optional model processing;
- produce derived `CommitmentProposal` and `ReplyProposal` values;
- synchronize only accepted/eligible projections and freshness.

## `CalendarService`

Reads selected EventKit calendars and returns bounded event projections. It has no mutation methods. If required Google calendars are not visible through EventKit, a later ADR defines a dedicated connector.

## `ModelProvider`

Optional Mac-only interface with typed requests, typed outputs, timeout, cancellation, model/version metadata, and no arbitrary tool access. A model cannot change storage capability, confirm ambiguous work, mutate Photos/Gmail/Calendar, or overwrite literal OCR.

## `EditorialPhotoSource`

- resolve user-selected PhotoKit folders/albums;
- fetch unseen assets and reconcile by identifier/checksum;
- observe changes while the Mac app is active;
- create managed copies without modifying Photos;
- report collection permission, availability, and freshness.

## `HNFavoriteSource`

- fetch the public favorites HTML for the configured username once daily;
- parse favorite item IDs through a versioned adapter;
- retrieve item metadata from the official HN API;
- optionally fetch a bounded readable form of the linked public page;
- store no HN credentials and fail closed when markup/access changes.

## `EditorialService`

Input: new/related saved sources, idea ledger, published-post index, prior feedback, and freshness. Output: zero or more typed candidate premises with evidence, duplicate/novelty analysis, likely format/effort, and next action. Deterministic policy selects zero or one primary Today lead.

## `ResearchService` (later)

Accepts an explicit source/idea, exact approved disclosure snapshot, question, and cost limit. Returns claims and opened source references. There is no scheduled or generic research API.

## Error categories

Use stable domain errors: authorization required, Workspace policy blocked, permission denied, stale input, unavailable dependency, CloudKit delayed/failed, schema invalid, source missing, model invalid, cancelled, and internal failure.

User-facing errors state what remains trustworthy and the smallest recovery action. An unavailable input never becomes an empty all-clear.
