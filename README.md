# PaddleIQ

PaddleIQ is a starter cross-device pickleball tracker. The iPhone app manages paddles, match history, social stats, and DUPR fields. The Watch app is the capture surface: it starts a workout, samples motion, classifies shot windows, tracks score, and syncs session events back to iPhone.

## Structure

- `Shared/` - Swift package with domain models, bundled paddle library data, analytics, DUPR abstraction, sync envelopes, and the placeholder shot classifier.
- `iOS/PickledApp/` - SwiftUI companion app screens and phone-side sync/Firebase clients.
- `watchOS/PickledWatchApp/` - SwiftUI Watch app, HealthKit workout wrapper, CoreMotion pipeline, and WatchConnectivity sender.
- `Firebase/` - Cloud Functions and Firestore rules/indexes for accounts, matches, friends, leaderboards, and a DUPR sync placeholder.
- `docs/shot-classifier-training.md` - Create ML training and model replacement guide.

## Xcode Setup

The repo includes `project.yml` for XcodeGen. If XcodeGen is installed:

```bash
xcodegen generate
open PaddleIQ.xcodeproj
```

Manual setup is also straightforward:

1. Create a new Xcode project with an iOS App target named `PickledApp`.
2. Add a Watch App target named `PickledWatchApp`.
3. Add `Shared/Package.swift` as a local package dependency to both targets.
4. Drag the files from `iOS/PickledApp` into the iOS target and the files from `watchOS/PickledWatchApp` into the Watch target.
5. Use the included `Info.plist` and entitlement files, then enable capabilities:
   - iOS target: WatchConnectivity, HealthKit if reading workout summaries, Push Notifications when Firebase messaging is added.
   - Watch target: HealthKit, Workout Processing, WatchConnectivity.
6. Replace the placeholder bundle/team IDs with your Apple Developer account settings.

## Firebase Setup

Replace the placeholder `paddleiq-dev` project alias in `.firebaserc` with your real Firebase project ID before running Firebase emulators or deploys.

## Current App Surface

- Paddle library and personal bag with bundled real-world paddle examples plus a custom paddle template.
- Match history with manual fallback entry.
- Paddle comparison dashboard with a composite "best paddle" score.
- Friend feed, leaderboard, profile, privacy toggle, and manual DUPR fields.
- Watch live match UI with large score buttons and a passive shot counter.
- CoreMotion windowing at 60Hz and a heuristic placeholder classifier designed to be swapped for Core ML.
- WatchConnectivity messages for match start, score updates, shot detection, and match end.

## Build Check

The shared package can be checked independently:

```bash
cd Shared
swift test
```

The app targets require the Xcode target setup above because watchOS/iOS app bundles are not represented by the Swift package.
