# Current Technical Sources

Accessed July 31, 2026. Recheck current platform requirements before implementation.

## Apple persistence and synchronization

- `NSPersistentCloudKitContainer`: https://developer.apple.com/documentation/coredata/nspersistentcloudkitcontainer
- Understanding synchronization: https://developer.apple.com/documentation/technotes/tn3163-understanding-the-synchronization-of-nspersistentcloudkitcontainer
- Debugging synchronization: https://developer.apple.com/documentation/technotes/tn3164-debugging-the-synchronization-of-nspersistentcloudkitcontainer
- CloudKit assets: https://developer.apple.com/documentation/cloudkit/ckasset
- CloudKit encrypted data/assets: https://developer.apple.com/documentation/cloudkit/encrypting-user-data

## Apple capture and system integration

- VisionKit document camera: https://developer.apple.com/documentation/visionkit/vndocumentcameraviewcontroller
- Vision text recognition: https://developer.apple.com/documentation/vision/recognizing-text-in-images
- PhotosPicker: https://developer.apple.com/documentation/photokit/photospicker
- Browse PhotoKit albums/collections: https://developer.apple.com/documentation/photokit/browsing-and-modifying-photo-albums
- Observe PhotoKit changes: https://developer.apple.com/documentation/photokit/observing-changes-in-the-photo-library
- EventKit: https://developer.apple.com/documentation/eventkit
- BackgroundTasks: https://developer.apple.com/documentation/backgroundtasks
- UserNotifications: https://developer.apple.com/documentation/usernotifications
- Keychain Services: https://developer.apple.com/documentation/security/keychain-services

## Google Workspace

- OAuth for native applications and PKCE: https://developers.google.com/identity/protocols/oauth2/native-app
- Gmail scopes: https://developers.google.com/workspace/gmail/api/auth/scopes
- Gmail synchronization/history: https://developers.google.com/workspace/gmail/api/guides/sync
- Gmail push/polling guidance: https://developers.google.com/workspace/gmail/api/guides/push
- Workspace third-party app controls: https://support.google.com/a/answer/7281227

## Hacker News

- Public favorites for `benbreen`: https://news.ycombinator.com/favorites?id=benbreen
- Official API documentation: https://github.com/HackerNews/API

## Interpretation notes

Private CloudKit synchronization is system-scheduled and may be delayed, so Desk exposes freshness rather than promising instant or exact-time delivery. CloudKit download staging files are temporary and must be moved into the app container.

Gmail `readonly` is a restricted scope. Body processing remains on the Mac, and UCSC Workspace policy is an early feasibility gate. Installed/user-owned clients use bounded polling rather than introducing Pub/Sub and a backend.

The official HN API exposes a user's submissions but not favorites. Desk isolates the public favorites HTML parser, uses it only to discover item IDs, then relies on the official item API. Markup change or access failure is a visible source failure, not permission for broader scraping.
