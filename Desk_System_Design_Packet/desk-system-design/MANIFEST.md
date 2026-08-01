# Design Packet Manifest

The Markdown documents are the canonical version 2 design.

- `README.md` — concise orientation.
- `DESIGN.md` — product and Apple-native architecture.
- `DECISIONS.md` — superseding architecture decisions.
- `IMPLEMENTATION_PLAN.md` — six small milestones and product gates.
- `AGENTS.md` — binding implementation constraints.
- `UI_SPEC.md` — information architecture and visual language.
- `DATA_MODEL.md` — two-store Core Data model.
- `API_CONTRACTS.md` — internal Swift service boundaries.
- `SECURITY.md` — trust boundaries and open-source/privacy posture.
- `EVALUATION.md` — usefulness, extraction, capture, and sync gates.
- `PROMPTS.md` — optional bounded model processors.
- `COST_AND_OPERATIONS.md` — no-backend operations and backup.
- `CODEX_BOOTSTRAP_PROMPT.md` — implementation-start prompt.
- `docs/architecture.mmd` and `.dot` — architecture sources.
- `docs/phase-1-issue-sequence.md` — initial issue sequence.
- `docs/SOURCES.md` — primary technical references.
- `mockups/` — three HTML interface directions.

## Superseded version 1 artifacts

The root packet `.docx`, `schemas/*.schema.json`, and `supabase/migrations/0001_initial.sql` describe the earlier Next.js/Python/Supabase proposal. They are retained temporarily for design history only. They are not implementation inputs and should move to a tagged archive or be removed before the first code milestone. Version 2 uses native Swift types and Core Data models rather than these JSON/Postgres contracts.

