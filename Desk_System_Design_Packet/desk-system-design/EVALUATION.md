# Evaluation Framework

Desk is evaluated by useful behavior, not feature count or model fluency.

## Core corpus

Keep private production evaluation material outside Git and synthetic/redacted fixtures inside `Tests/Fixtures`.

- Gmail: explicit requests, promises, dates, FYI, newsletters, receipts, resolved threads, ambiguous responsibility, and both configured accounts.
- Calendar: conflicts, all-day events, travel/preparation, soft holds, and changed events.
- Capture: screenshots, clear/difficult print, archival pages, metadata cards, duplicates, retakes, and interrupted sessions.
- Today: manually labeled workdays identifying the few items that truly required attention.
- Editorial: selected Photos captures, HN favorites, prior ideas, published/abandoned posts, duplicates, weak topics, and strong source combinations.

## Commitment and reply gates

- at least 95% recall for explicit dated commitments in the labeled set;
- at least 90% precision for automatically confirmed commitments;
- at least 85% precision for surfaced reply debt;
- 100% evidence/manual-origin coverage;
- no inferred date displayed as explicit;
- no resolved thread resurfaced without new evidence;
- no more than two false-positive surfaced obligations per weekday during pilot.

## Today gates

- all cardinality limits pass;
- readable in under three minutes;
- ambiguous work never appears confirmed;
- every stale/unavailable source is visible;
- no all-clear state with unavailable Gmail/calendar input;
- at least 70% of pilot days rated useful;
- daily use does not expose an expanding second tier.

## Capture gates

- Photos identifier and Desk checksum preserved;
- managed copy appears once across devices;
- original and OCR version always retrievable;
- correction never overwrites literal OCR;
- page order and inherited archive metadata remain exact;
- interrupted ten-page session resumes without lost/duplicate pages;
- uncertain text is visibly reviewable.

## Synchronization/privacy gates

- manual phone commitment round-trips to Mac and back;
- explicit user correction wins over older generated output;
- local-only Gmail bodies and traces never enter CloudKit payloads;
- CloudKit delays/errors are visible;
- managed assets survive staging-to-app-container transfer;
- clean restore reconstructs records and checksum manifest.

## Editorial gates

- every candidate cites saved Photos/HN/archive sources;
- one Today primary maximum; zero is valid;
- no previously published or rejected premise resurfaces without materially new evidence;
- generic topic labels do not count as ideas;
- at least half of surfaced primary leads receive `develop` or `hold` during the pilot;
- newly added Photos assets/HN favorites ingest once;
- an HN parser failure or inaccessible article is explicit and does not fabricate content.

## Gmail feasibility gate

Before building extraction, authorize both configured accounts and document whether UCSC Workspace policy permits read-only Gmail access. A blocked institutional account changes scope or requires administrator help; do not improvise a less secure connector.

## Model evaluation

Models are optional. Any model/prompt change runs only the relevant task corpus and records output validity, precision/recall, abstention, latency, and resource use. Apple Vision remains the literal OCR baseline. Do not fine-tune in the initial system.

## Pilot sequence

- five workdays: manual Today/ranking;
- one real archive session: capture workflow;
- ten workdays: local editorial desk from selected Photos/HN sources;
- twenty workdays: Gmail-derived commitments and reply debt;
- only then evaluate whether explicit hosted research deserves implementation.

Desk is succeeding after 60–90 days if it is the default morning check, materially reduces missed obligations, makes repair easier, and captures archival sessions without later file chaos. Features that create a new backlog or recurring maintenance should be removed.
