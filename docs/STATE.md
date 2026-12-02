# State

Next: prd-build M1 fix (round 2: R18 P0, R19 P1 first, then R20 P3, R21 P4), Sonnet, medium

Mode: auto
Phase: build (fix)
Milestone: M1
Base: 03be4ec
Loop: M1 review round 2 done: R1 to R17 verified fixed; new R18 (P0 store read error wipes stickers), R19 (P1 Go dead after Stop), R20 (P3 double-advance race), R21 (P4 iOS alert actions). Proof tests skipped in test/review/m1_round2_test.dart; each fix removes its skip. 75 tests pass, 3 skipped, lint clean. Emulator shots stay in docs/deferred/DEVICE.md (DEV-4, DEV-5).
Deferred: device 8, store 0, manual 1, stuck 0
Read first: docs/reviews/M1.md (Round 2), lib/features/progress/data/progress_repository.dart, lib/core/storage/json_file_store.dart, lib/features/home/ui/home_screen.dart, lib/features/session/session_controller.dart, test/review/m1_round2_test.dart
Open findings: P0 1 (R18), P1 1 (R19), P2 0, P3 1 (R20), P4 1 (R21); docs/reviews/M1.md Round 2
Gates: questions 2026-12-01, prototype 2026-12-02, plan auto 2026-12-02, M1 review 2026-12-02 (demo skipped, auto)
