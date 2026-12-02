# 0006 iOS is built but verified later (no Mac)

Status: accepted, 2026-12-02
Context: Development happens on Windows; iOS builds and the simulator need macOS. The user has no Apple Developer account yet.
Decision: Keep the iOS project and iOS-specific config (Info.plist, portrait, audio session) in the repo and covered by Dart tests; every iOS run, screenshot and store step goes to docs/deferred/ (DEVICE.md, STORE.md) with exact steps.
Consequences: iOS-only bugs can surface late. Shared Dart code and widget tests reduce that risk; revisit when a Mac or cloud macOS runner is available.
