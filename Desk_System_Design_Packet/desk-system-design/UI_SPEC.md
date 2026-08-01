# Interface Specification

## 1. Character

Desk should feel quiet, exact, and authored: Swiss grid discipline softened by generous space, good typography, and restrained grouping. It must not resemble a generic AI dashboard.

Avoid:

- eyebrow labels above every heading;
- colored status pills for ordinary metadata;
- purple/blue gradients;
- fleets of rounded cards floating on tinted backgrounds;
- anthropomorphic agents, sparkles, “magic,” and animated thinking states;
- productivity scores, streaks, gamification, or an infinite backlog;
- excessive borders or hard edges around every fragment.

Use:

- a clear modular grid;
- strong typographic hierarchy;
- thin rules and whitespace for structure;
- one restrained accent color;
- modest corner radii only where containment or touch affordance benefits;
- tabular figures for time/counts;
- progressive disclosure for evidence and system detail.

## 2. Navigation

There are three destinations:

- **Today:** schedule, actions, replies, repairs, freshness.
- **Capture:** scan, camera, Photos import, note, manual commitment.
- **Library:** review, commitments, sources, archive sessions, ideas, search, and settings.

On iPhone use a compact bottom tab bar. On Mac use a narrow sidebar or top rail. Review is a Library state, not a fourth product inbox. Sync/account status lives in Settings and appears on Today only when it affects interpretation.

## 3. Today

The top of Today contains date, next event, and a single human-readable freshness line.

### Schedule

Show chronological events with time aligned to a consistent column. Conflicts and preparation needs receive stronger emphasis; routine events remain quiet.

### Must do

At most three items. Each shows title, due state, one-sentence reason, smallest next action, and evidence access. Primary actions are Done, Defer, and Source. Incorrect/Not mine live in a secondary menu.

### Needs reply

At most three compact rows containing sender, thread age, request summary, and why it remains unresolved. Actions: Open Gmail, Resolved, Waiting, Defer, Does not need reply.

### Repair

At most two overdue obligations presented as practical repair choices, never punitive red alerts.

### Editorial desk

At most one primary Res Obscura lead, placed after operational sections. Show the premise, the saved sources that caused it to surface, likely format/remaining effort, and one next action. Actions are Develop, Hold, Already covered, Reject, and Inspect sources. Secondary leads remain collapsed in Library. When no candidate clears the evidence/novelty threshold, omit the section.

### Completion

Finishing Today does not expose more work. The end state names current source freshness and leaves Library as a deliberate choice.

## 4. Capture

Offer five direct actions: Scan documents, Camera, Import from Photos, Quick note, and Add commitment. The default path succeeds without tags.

An archive session asks first for repository and project. Other metadata is optional and inherited. Scanning prioritizes speed, page count, last thumbnail, retake, and finish. Review supports reorder, preferred retake, OCR uncertainty, batch metadata, and rights.

## 5. Library

Library supports search and a small number of filters: commitments, captures, archive sessions, review, and ideas. The idea view shows evidence, related/rejected/published ideas, and source freshness. Do not use a dashboard of counts. Present records as typographic lists with consistent columns; reserve cards for sources needing visual thumbnails.

Source detail distinguishes:

- Photos original identity;
- Desk-managed copy and checksum;
- literal OCR;
- corrected transcription;
- model annotation;
- linked commitments/ideas;
- synchronization, hosted-research, and export capabilities;
- rights and repository metadata.

## 6. Interaction states

Every screen handles offline, CloudKit delayed, iCloud unavailable, Gmail unauthorized/blocked/stale, Photos permission limited, OCR uncertain, and model unavailable. Empty Today says “No confirmed actions from current data” and gives freshness; it never claims “all caught up” from incomplete sources.

## 7. Accessibility

Support Dynamic Type, VoiceOver, keyboard navigation on macOS, reduced motion, sufficient contrast, and large tap targets. Color never carries meaning alone. Narrow layouts replace tables with semantic stacked rows.

## 8. Mockup directions

The initial HTML studies in `mockups/` deliberately explore three visual systems over the same content:

1. **International:** rigorous asymmetric grid, Helvetica-like sans serif, numbered sections, black/red accent.
2. **Paper:** warm editorial canvas, serif/sans pairing, softer spatial grouping, forest accent.
3. **Index:** compact monochrome ledger, column alignment, blue accent, higher information density.

The chosen direction may combine elements, but the implementation should adopt one coherent spacing/type/rule system rather than accumulate components from all three.
