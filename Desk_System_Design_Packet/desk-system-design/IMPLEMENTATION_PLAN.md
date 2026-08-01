# Implementation Plan

Build Desk as a short sequence of complete personal workflows. Do not scaffold later infrastructure.

## Milestone 0: Native foundation and sync proof

### Build

- private GitHub repository and secret-safe ignore rules;
- one Xcode project with iOS and macOS targets;
- shared Swift package for domain and policy;
- Core Data stack with one CloudKit-backed store and one Mac-local store;
- minimal `Source`, `EvidenceLink`, and `Commitment` entities;
- sync/freshness diagnostics;
- unit tests and an end-to-end CloudKit smoke test on Benjamin's devices.

### Acceptance

A manual commitment created offline on the phone appears once on the Mac after synchronization. Completing it on the Mac updates the phone. Local-only test data never appears in CloudKit. Sync delay/failure is visible.

### Do not build

Gmail, OCR, local models, archive sessions, hosted research, generic configuration, or visual polish.

## Milestone 1: Today

### Build

- deterministic ranking policy;
- Today screen with schedule, three must-do, three replies, two repairs, and freshness;
- manual commitment capture and correction;
- EventKit calendar read, subject to user permission;
- local morning reminder;
- evidence inspection and explicit manual origin.

### Acceptance

Today is readable in under three minutes, respects every limit, works offline, and never shows an ambiguous item as confirmed. A missing/stale source cannot produce an all-clear message.

### Product gate

Use the manual Today surface for five workdays. Revise the ranking and interaction model before adding Gmail.

## Milestone 2: Native capture

### Build

- PhotosPicker and Share Extension;
- camera and VisionKit document scanner;
- Photos asset identity plus immutable managed copy;
- SHA-256 deduplication and page ordering;
- private CloudKit asset synchronization;
- Apple Vision OCR and separate correction revisions;
- archive-session metadata inherited across pages;
- capture review inside Library.

### Acceptance

A selected Photos item retains its original Photos identity, creates one managed copy, appears on the Mac, preserves its checksum, and produces reviewable OCR. A ten-page archive session survives interruption without losing order or duplicating pages. Desk never modifies the Photos original.

### Product gate

Run one real archival session and measure pages per minute, correction burden, sync latency, and metadata friction.

## Milestone 3: Editorial sources and idea synthesis

### Build

- user selection of the `Res Obscura` Photos folder/albums;
- PhotoKit change observation plus reconciliation on Mac launch;
- import/OCR/classification for newly seen assets only;
- public HN favorites-page adapter for `benbreen`;
- official HN API metadata retrieval and bounded linked-page reading;
- local index of published Res Obscura posts;
- small idea ledger with evidence, duplicate relationships, and user decisions;
- local-model editorial synthesis plus deterministic daily selection;
- one optional editorial lead in Today and secondary leads collapsed in Library.

### Acceptance

A new item added to the selected Photos collection appears once with OCR/provenance. A new HN favorite appears once without HN credentials. The workflow links every candidate to saved sources, detects previously covered ideas, allows `no lead`, and never displays more than one primary lead in Today. A parser/page/model failure leaves existing sources intact and visible.

### Product gate

Use the editorial section for ten workdays. At least half of displayed primary leads should be marked `develop` or `hold`; otherwise reduce frequency, change the evidence gate, or remove the section.

## Milestone 4: Gmail feasibility and ingestion

### Build

- OAuth with PKCE for `breen85@gmail.com` and one UCSC Gmail account;
- separate Keychain token storage per account;
- UCSC policy/consent feasibility test before the full connector;
- bounded polling and history state on the Mac;
- deterministic candidate filters;
- local-only body cache with deletion/rebuild support;
- synchronized account freshness.

### Acceptance

Both accounts authorize or the UCSC blocker is explicitly documented. Polling resumes without duplicating threads. Full bodies and tokens remain in the Mac-local store and logs contain neither.

## Milestone 5: Commitments and reply debt

### Build

- typed local extraction of requests, promises, dates, responsibility, and reply state;
- review queue for ambiguous suggestions;
- source excerpt and Gmail deep link;
- user corrections and suppression rules;
- derived private records synchronized through CloudKit;
- repair actions for overdue commitments.

### Acceptance

Every surfaced record is manual or has source evidence. The system recognizes later user replies, preserves due-date semantics, and maintains the configured false-positive threshold. A stale Gmail account is obvious on Today.

### Product gate

Use Desk for twenty workdays and compare twice weekly with a manual Gmail/calendar review. Continue only if it reduces missed obligations without creating avoidance-inducing noise.

## Milestone 6: Selective hosted research

Only after the operational, capture, and local editorial core succeeds:

- add manual `Research this` from a selected source or idea;
- use hosted research only for exact approved material;
- store claim/source provenance and cost.

Do not add scheduled hosted research, webhooks, or a general agent console without a new decision supported by pilot evidence. Local daily selection from already saved sources remains bounded to one primary lead.

## Release discipline

Each pull request names one milestone and one acceptance criterion. Every feature must preserve evidence, work offline where appropriate, expose stale inputs, and avoid external write actions. Failure at a product gate should simplify or remove the feature rather than add another model or subsystem.
