# 0001 Flutter, Riverpod and go_router

Status: accepted, 2026-12-02
Context: One shared design for iOS and Android, built and tested from a Windows machine, by agents that need fast unit and widget tests.
Decision: Flutter with Riverpod (Notifier/AsyncNotifier, provider overrides for fakes) and go_router (paths /, /move, /done, /stickers, /parent; sheets and alerts are not routes).
Consequences: Widget tests run on Windows without a device. Platform feel comes from adaptive widgets and per-platform sheet/alert shapes. Revisit only if a native-only feature appears.
