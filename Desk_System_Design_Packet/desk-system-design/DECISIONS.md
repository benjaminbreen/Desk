# Architecture Decision Record

These decisions supersede the version 1 hybrid web/Supabase architecture.

## ADR-001: Build one Apple-native application

**Decision.** Use a shared Swift codebase with iOS and macOS targets.

**Why.** Native capture, Photos integration, Vision OCR, EventKit, Keychain, local notifications, and personal-device synchronization are core. A separate web client adds a runtime and interface without adding needed value.

## ADR-002: Use private CloudKit instead of a hosted control plane

**Decision.** Mirror selected Core Data records through the user's private CloudKit database. Use CloudKit assets for selected managed copies.

**Why.** Desk has one user on Apple devices and is not a deployed service. CloudKit removes Supabase, Auth, RLS, Vercel, Edge Functions, Realtime, custom APNs infrastructure, and the custom sync protocol.

**Constraint.** Synchronization is opportunistic. The product displays freshness and does not promise exact-time delivery.

## ADR-003: Use separate cloud-backed and Mac-local stores

**Decision.** The CloudKit-backed store contains cross-device operational records. Full Gmail bodies, connector caches, local indexes, and sensitive processing traces remain in a Mac-local Core Data store.

**Why.** This makes the privacy boundary structural while allowing commitments and captures to appear on both devices.

## ADR-004: Photos owns originals; Desk owns managed copies

**Decision.** Preserve the Photos asset identifier and create an immutable Desk-managed copy for selected items. Never modify or delete the Photos original.

**Why.** Photos remains the familiar canonical library while Desk can checksum, OCR, index, synchronize, and export a stable copy.

## ADR-005: Poll Gmail on the Mac

**Decision.** Authorize two read-only Gmail accounts through native OAuth and poll recent changes while the Mac app or its login helper is active.

**Why.** Gmail push requires Pub/Sub and backend infrastructure. Polling is adequate for a personal installed application. Full bodies remain local; derived records synchronize.

## ADR-006: Prefer EventKit for calendars

**Decision.** Read selected calendars through EventKit when those accounts are configured in Apple Calendar.

**Why.** This avoids a separate Google Calendar OAuth, cache, and incremental synchronization implementation.

## ADR-007: Today is deterministic and live

**Decision.** Compute Today from current structured records when displayed. Do not use a Morning Editor model or immutable daily report as the primary representation.

**Why.** A live query is simpler, fresher, correctable, and easier to test. Code enforces the visible limits.

## ADR-008: Replace privacy tiers with independent capabilities

**Decision.** Store synchronization scope, hosted-research permission, and export permission separately.

**Why.** A tier hierarchy made lawful P0-to-derived-private transformations ambiguous. Independent capabilities describe the actual actions being authorized.

## ADR-009: Models are optional bounded processors

**Decision.** Apple Vision owns literal OCR. Optional Mac-local models return typed suggestions through a narrow provider interface. Model identifiers remain configuration, not architecture.

**Why.** The core product must remain useful when Ollama or a hosted model is unavailable.

## ADR-010: No generic agent or command infrastructure

**Decision.** Use explicit domain operations such as review a Gmail candidate or research this source. Do not create a general agent queue, remote shell, or Control console.

**Why.** The app needs a few workflows, not an orchestration platform.

## ADR-011: Remain single-user and open-sourceable

**Decision.** Optimize for one user and one private iCloud database. Public source code contains no live CloudKit container, Google credentials, personal data, or private fixtures. Each installation provisions its own identifiers and credentials.

## ADR-012: No external write actions in the initial system

**Decision.** Desk may read Gmail and calendars and update its own records. It does not send/archive email, modify calendar events, publish, or delete Photos assets.

## ADR-013: Add hosted scheduling only after measured need

**Decision.** Begin with opportunistic Mac processing and a local reminder to open Today. A tiny scheduler may be designed later only if exact-time operation while the Mac sleeps proves essential.

## ADR-014: Treat editorial synthesis as a core bounded workflow

**Decision.** The Mac reviews only newly added items from a selected Photos collection and the public HN favorites list for `benbreen`, compares them with prior ideas/published posts, and may place one evidence-backed lead in Today.

**Why.** Surfacing connections in deliberately saved material is one of Desk's primary purposes. Limiting the input collections and output count preserves usefulness without restoring an agent platform.

## ADR-015: Use a narrow HN favorites adapter

**Decision.** Parse IDs from the public favorites HTML once daily, then use the official HN API for item metadata. Store no HN login or cookie. Fail visibly if the page shape changes.

**Why.** The official API exposes submissions but not favorites. The public favorites page contains the intended signal; a small isolated adapter is acceptable for this personal app and can be removed without affecting other sources.
