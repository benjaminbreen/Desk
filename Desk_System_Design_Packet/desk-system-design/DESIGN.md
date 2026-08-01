# Desk: Product and Technical Design

**Status:** Revised build design, version 2.0  
**Date:** July 31, 2026  
**Owner:** Benjamin Breen  
**Audience:** A single user on Benjamin's Mac and iPhone

## 1. Product decision

Desk should be a small Apple-native system for daily attention and research capture. Its value is not the number of integrations or agents it contains. Its value is that it reliably turns a few kinds of evidence into a few useful decisions:

- an email becomes a proposed or confirmed commitment;
- a calendar event becomes schedule context or a preparation action;
- a photograph or screenshot becomes a searchable source with provenance;
- a saved photograph or HN favorite becomes evidence for a specific Res Obscura premise;
- an overdue promise becomes a repair action;
- the most consequential current records become a bounded Today view.

The application will be open-sourceable but is not a deployed product. It supports one user, one Apple ID, one primary Mac, one iPhone, and two Gmail accounts. This constraint is an architectural advantage: use Apple's private device synchronization rather than operating a general cloud backend.

## 2. Goals

Desk should:

1. reduce missed commitments and genuinely unanswered messages;
2. offer one morning surface readable in under three minutes;
3. make native capture fast enough to use during archival work;
4. preserve the Photos original, an immutable managed copy, OCR, corrections, and source metadata separately;
5. synchronize useful private records between Mac and iPhone;
6. make stale or unavailable inputs obvious;
7. preserve evidence and uncertainty in every surfaced item.
8. surface at most one worthwhile Res Obscura lead from deliberately saved material, while usually rejecting or holding the rest.

## 3. Non-goals

Desk is not:

- a multi-user service or commercial product;
- a browser-based application;
- a general agent platform or chat interface;
- an autonomous email/calendar writer;
- an exact-time cloud scheduler;
- a replacement for Photos, Gmail, Apple Calendar, NotebookLM, Jamesiana, or a writing app;
- a continuous web researcher, generic link roundup, or unbounded idea feed.

The initial system does not send email, alter calendars, publish, delete Photos assets, execute shell commands, or browse autonomously.

## 4. Product principles

### One live decision surface

Today is a deterministic view over current records, not an immutable generated report. Completing the visible items does not reveal an endless second tier.

### Capture first

Capture must succeed with almost no categorization. Archive-session metadata is entered once and inherited. Classification can happen later.

### Provenance before prose

Every surfaced commitment, reply, repair, quotation, or idea links to a source or is explicitly marked manual. Original files, literal OCR, corrected transcription, and model annotation are distinct.

### Private synchronization, local sensitive processing

CloudKit synchronizes selected private records and managed assets. Full Gmail bodies and connector caches remain in the Mac-local store.

### Models suggest; code decides

Deterministic code owns ranking limits, privacy decisions, state transitions, notification volume, and synchronization scope. Model output enters review unless an evaluated high-precision rule says otherwise.

### Quiet failure

Stale Gmail or calendar data is a visible qualification, never an empty all-clear. A failed OCR or model pass leaves the source intact and reviewable.

## 5. Runtime architecture

```mermaid
flowchart LR
  subgraph PHONE[iPhone app]
    PT[Today]
    PC[Capture]
    PL[Library]
    Photos[Photos]
    VisionPhone[Vision / VisionKit]
  end

  subgraph ICLOUD[User's private iCloud]
    CK[(CloudKit records)]
    Assets[(Selected CKAssets)]
  end

  subgraph MAC[macOS app]
    MT[Today / Review / Library]
    CloudStore[(Cloud-backed Core Data store)]
    LocalStore[(Mac-local Core Data store)]
    Gmail[Gmail poller: personal + UCSC]
    VisionMac[Apple Vision OCR]
    LocalModel[Optional Ollama adapter]
    PhotoWatch[Selected Photos collection watcher]
    HN[HN favorites importer]
  end

  PC --> Photos
  PC --> VisionPhone
  PT <--> CK
  PL <--> CK
  CK <--> CloudStore
  Assets <--> CloudStore
  MT <--> CloudStore
  Gmail --> LocalStore
  Gmail --> CloudStore
  VisionMac --> CloudStore
  LocalModel --> LocalStore
  LocalModel --> CloudStore
  PhotoWatch --> LocalStore
  PhotoWatch --> CloudStore
  HN --> LocalStore
  HN --> CloudStore
```

### 5.1 Shared application

Use one Xcode project with iOS and macOS targets plus a shared Swift package containing domain types, policy, persistence adapters, and tests. Platform-specific services live behind narrow protocols.

Do not create a web client, localhost REST API, or cross-language schema pipeline. The app should use Swift structured concurrency and observable services directly.

### 5.2 Persistence and synchronization

Use `NSPersistentCloudKitContainer` with two stores:

- **Cloud-backed store:** commitments, evidence links, capture metadata, selected OCR/transcriptions, archive sessions, ideas, feedback, settings, and freshness summaries.
- **Mac-local store:** Gmail bodies, Gmail history state, extraction inputs, full local search index, large processing intermediates, local-model cache, and diagnostic traces.

CloudKit synchronization is opportunistic and system-managed. The UI shows last successful import/export and never promises immediate delivery. Explicit user edits win over older generated suggestions.

### 5.3 Managed images

Photos is the original library. For every selected capture, Desk stores:

- Photos local identifier when available;
- original filename and capture date;
- SHA-256 checksum;
- immutable managed copy;
- OCR versions and corrected transcription;
- archive-session and rights metadata;
- sync/disclosure capabilities.

When private sync is enabled for the capture, the managed copy is stored as a CloudKit asset. CloudKit staging files are copied immediately into the app container on download. Desk never modifies or deletes the Photos asset.

### 5.4 Gmail

The macOS app authorizes `breen85@gmail.com` and one UCSC Gmail account through installed-app OAuth with PKCE. Tokens live in Keychain and are keyed by account.

The connector uses bounded polling, not Gmail Pub/Sub:

- retrieve recent and changed thread metadata;
- deterministically exclude bulk/promotional/automated mail;
- fetch bodies locally only for candidates;
- retain a bounded local cache;
- extract proposed commitments and reply-debt records;
- synchronize only the normalized record, a short excerpt when allowed, Gmail identifiers/deep link, and freshness.

The UCSC OAuth path is an early feasibility gate because Workspace policy may block the requested scope.

### 5.5 Calendar

Use EventKit against calendars already configured in Apple Calendar. This avoids another OAuth and sync implementation. Add a Google Calendar connector only if required calendars are unavailable through EventKit.

### 5.6 OCR and local models

Apple Vision is authoritative for literal OCR. A user correction creates a new transcription revision. Optional local-model analysis may classify a capture, extract an obligation, or suggest an idea, but it never overwrites OCR or silently confirms an ambiguous commitment.

Model names belong in local settings. Desk should work without Ollama: manual commitments, capture, OCR, synchronization, and Today are core functionality.

### 5.7 Editorial source intake

The editorial workflow has two deliberately selected inputs rather than general browsing:

- a Photos folder/album chosen by the user, initially named `Res Obscura`;
- the public Hacker News favorites list for `benbreen`.

PhotoKit enumerates the chosen collection and observes or reconciles changes while the Mac application is active. Desk imports only unseen asset identifiers/checksums, keeps a managed copy, runs Apple Vision OCR, and then sends OCR plus limited image context to the configured local model.

The official HN API does not expose favorites. Desk therefore uses a small versioned HTML adapter to read item IDs from the public favorites page once per day, then retrieves item metadata through the official HN API. No HN login or cookie is stored. A parser failure is visible and does not trigger broader scraping. The initial import is bounded; subsequent runs process new favorite IDs only.

For a new HN favorite, Desk may fetch the linked public page through a bounded reader that enforces content type, size, timeout, and redirect limits. Paywalls, authentication, and access controls are not bypassed. Titles and snippets are discovery material; an editorial claim requires an opened source or is marked as an unverified lead.

### 5.8 Editorial synthesis

One local workflow compares new Photos/HN sources with:

- the existing source and idea ledger;
- prior user decisions (`develop`, `hold`, `reject`, `already covered`);
- a local index of published Res Obscura posts;
- the configured editorial brief.

It may produce candidate premises, but deterministic policy decides what reaches Today. A primary lead requires a specific premise, at least one unusually strong source or two related sources, a novelty check, a plausible format, and a smallest next research action. The daily limit is one primary lead plus up to two collapsed secondary leads in Library. Returning no lead is normal.

## 6. Today

Today is computed when displayed from synchronized records and local calendar access.

It contains:

1. **Schedule:** chronological events, conflicts, and preparation flags.
2. **Must do:** zero to three confirmed actions.
3. **Needs reply:** zero to three unresolved threads.
4. **Repair:** zero to two overdue commitments with a concrete recovery action.
5. **Editorial desk:** zero or one evidence-backed Res Obscura lead.
6. **Freshness:** Gmail accounts, calendar, selected Photos collection, HN favorites, CloudKit, and last Mac processing time.

The editorial lead is visually secondary and never displaces an operational item. It shows premise, why the saved evidence supports it, likely format/effort, and one next action. Today contains no generic encouragement, productivity score, streak, agent status theater, or infinite backlog.

## 7. Capture

The native capture surface supports:

- document scanning with VisionKit;
- ordinary camera capture;
- PhotosPicker import;
- Share Extension import from Photos;
- quick note;
- manual commitment;
- archive sessions with inherited repository metadata.

The quickest path requires only Save. Privacy/disclosure defaults come from the capture type and can be changed later.

## 8. Privacy capabilities

Replace the old P0-P3 hierarchy with independent capabilities:

- `sync_scope`: `local_only` or `private_icloud`;
- `hosted_research_allowed`: Boolean;
- `export_allowed`: Boolean.

Canonical examples:

| Material | Sync | Hosted research | Export |
|---|---|---:|---:|
| Gmail body/cache | local only | no | no |
| Derived commitment and short excerpt | private iCloud | no | no |
| Selected archive photograph | private iCloud | explicit approval | rights-dependent |
| Public source metadata | private iCloud | yes | yes |

Capabilities apply to an exact source or disclosure snapshot. Changing a capability does not rewrite or downgrade the canonical source.

## 9. Optional hosted research

Local editorial synthesis is part of the core. Hosted web research is not. A later `Research this` action may create a narrow request from a selected source or idea. The Mac performs the request using an API key in Keychain and stores the result with opened sources and claim-level provenance.

There is no daily autonomous scout, webhook service, cloud scheduler, or agent command console. If explicit research proves valuable, add only the smallest workflow required.

## 10. Reliability and backups

- CloudKit is synchronization, not the only backup.
- Photos remains the source of original photographs.
- The Mac exports Core Data records, managed-copy checksums, OCR, and source manifests to an encrypted local backup.
- Every processing operation is idempotent by stable operation ID and checksum.
- A failed or delayed CloudKit sync is visible but does not prevent local capture.
- The app can rebuild derived data without destroying originals or user corrections.

## 11. Success criteria

Desk succeeds when, during ordinary use:

- the user opens Today most workdays and reads it in under three minutes;
- known explicit commitments are rarely missed;
- surfaced false obligations remain low enough that Today is trusted;
- a phone capture appears on the Mac with source identity, managed copy, and OCR intact;
- the editorial desk surfaces a small number of specific, source-backed leads and accepts `no lead` without noise;
- Gmail failures and stale accounts are obvious;
- the system reduces rather than creates review burden.

The key end-to-end acceptance test is: capture a source on the phone, see it on the Mac, extract a Gmail commitment, see it on both devices, correct it once, and have Today reflect the correction without losing its evidence.
