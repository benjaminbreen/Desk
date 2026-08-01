# Cost and Operations

## Cost posture

Desk should have no required monthly infrastructure bill.

- CloudKit private data/assets use the user's iCloud account and quota.
- Gmail API polling has no dedicated Desk server.
- Apple Vision and deterministic ranking run on-device.
- Ollama is optional and local.
- Apple Developer membership is the practical requirement for durable device installation, CloudKit entitlements, and Share Extension testing.
- Hosted research, if later enabled, has an explicit per-request and monthly budget.

There is no Supabase, Vercel, report-email provider, hosted scheduler, or custom APNs service.

## Runtime

The iPhone app captures, reviews, and displays synchronized records. The macOS app processes Gmail, reconciles the selected Photos collection and HN favorites, and runs heavier local editorial work while active. A narrowly scoped macOS login item may perform those same bounded checks after the foreground application proves stable.

The application does not promise an exact 6:45 processing time. It schedules a minimal local reminder; Today computes on open from the best current data and states its freshness.

## Health

Settings shows:

- iCloud account and last CloudKit import/export;
- each Gmail account's authorization and last successful poll;
- EventKit permission and selected calendars;
- Photos permission;
- selected Res Obscura Photos collection and last reconciliation;
- HN favorites adapter and last successful check;
- OCR/model availability;
- managed-asset queue and backup age;
- actionable recent failures.

Health appears on Today only when stale state affects interpretation.

## Backup

CloudKit is not the only backup. Maintain an encrypted Mac backup of both Core Data stores, managed assets, OCR/transcriptions, and checksum/source manifests. Photos remains the original image library. Perform a restore before relying on Desk for unique archive-session metadata.

## Open-source configuration

The repository provides example entitlements and `Secrets.xcconfig.example`. Each installation creates its own bundle identifier, CloudKit container, Google OAuth client, and signing configuration. Personal identifiers and provisioned credentials remain untracked.
