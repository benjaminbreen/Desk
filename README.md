# Desk

Desk is a private, single-user SwiftUI application for iPhone and Mac. This
repository is currently in **M0-03: Commitment synchronization proof**. The
Mac-local workflow is usable; private CloudKit synchronization remains off.

The foundation includes:

- native iOS and macOS application targets;
- one shared SwiftUI shell using the selected “Paper” visual direction;
- the `DeskCore` domain package and unit tests;
- a `DeskPersistence` package with structurally separate cloud-capable and
  Mac-local Core Data configurations;
- a working manual-commitment workflow with local add, edit, complete, reopen,
  search, and filtering;
- placeholder-safe build configuration with no personal identifiers or secrets.

Real CloudKit synchronization, Gmail, Photos, OCR, calendar access, and model
processing are intentionally absent from this slice.

## Run the Mac app

1. Open `Desk.xcodeproj` in Xcode.
2. Select the **Desk macOS** scheme and **My Mac** destination.
3. Press the Run button.

No Apple Developer membership is required for this local build. Commitments are
stored under the app's Application Support directory and remain on the Mac.

## Verify

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift test \
  --package-path Packages/DeskCore

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift test \
  --package-path Packages/DeskPersistence

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project Desk.xcodeproj -scheme "Desk iOS" \
  -destination "generic/platform=iOS Simulator" CODE_SIGNING_ALLOWED=NO build

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project Desk.xcodeproj -scheme "Desk macOS" \
  -destination "platform=macOS" CODE_SIGNING_ALLOWED=NO build
```

The canonical product and architecture documentation is in
[`Desk_System_Design_Packet/desk-system-design`](Desk_System_Design_Packet/desk-system-design/README.md).
