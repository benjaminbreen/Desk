# Codex Bootstrap Prompt

```text
Implement Desk as a private, single-user SwiftUI application for iPhone and macOS. Read README.md, DESIGN.md, DECISIONS.md, IMPLEMENTATION_PLAN.md, SECURITY.md, DATA_MODEL.md, UI_SPEC.md, EVALUATION.md, and AGENTS.md.

Work only on the active milestone in config/build_phase.yaml and one acceptance criterion. Before editing, state the exact files, privacy/store-boundary impact, tests, and any design conflict.

The active architecture is one Xcode project with shared Swift packages, Core Data, a private CloudKit-backed store for selected records, and a separate Mac-local store for Gmail bodies and sensitive processing data. Photos owns originals; Desk owns immutable managed copies. Apple Vision owns literal OCR. Gmail is read-only and polled on the Mac. Today is deterministic.

Do not add a web app, Supabase, Vercel, Python service, localhost API, custom APNs server, custom sync engine, generic command/agent framework, Gmail Pub/Sub, external write action, or production credentials.

Use synthetic/redacted fixtures. Run relevant tests and report commands/results. Stop if work would request a new OAuth scope, upload local-only data, modify Photos/Gmail/Calendar, weaken evidence/Today limits, add a backend, or expand beyond one user.
```

## First issue

```text
Implement Milestone 0's smallest synchronization proof: create the shared domain package, two-store persistence coordinator, and a manual Commitment record in the private CloudKit-backed store. Demonstrate an offline phone-created record appearing once on the Mac and a Mac completion returning to the phone. Include visible sync state and a test proving a local-only fixture cannot be routed to the cloud-backed store. Do not add Gmail, capture, OCR, or later-milestone scaffolding.
```

