# State

Next: prd-build M4 (fix round: R1 to R3 first), Sonnet, medium

Mode: auto
Phase: build
Milestone: M4
Base: 4286acc
Loop: M4 reviewed round 1 (docs/reviews/M4.md, 209 tests pass, analyzer clean). Open: R1 P1 Android manifest lacks the TTS_SERVICE query, so flutter_tts cannot reach the speech engine on Android 11+ (no spoken prompts); R2 P2 STORE-7 storeFile with backslashes breaks key.properties; R3 P2 privacy text says progress stays only on the phone, but Android Auto Backup and iCloud backups keep the file. P3 R4 to R9 can go in the same round if cheap; M3 R3 stays open (needs UX words). Release build not run (D: 2.5 GB, needs 4 GB; DEV-17). Emulator offline.
Deferred: device 17, store 9, manual 1, stuck 0
Read first: docs/reviews/M4.md, docs/ARCHITECTURE.md, docs/deferred/STORE.md, docs/store/privacy.md
Open findings: P0 0, P1 1 (M4 R1), P2 2 (M4 R2, R3), P3 7 (M4 R4 to R9, M3 R3), P4 2 (M4 R10, R11)
Gates: questions 2026-12-01, prototype 2026-12-02, plan auto 2026-12-02, M1 review 2026-12-02 (demo skipped, auto), M2 review 2026-12-02 round 1 and round 2 (demo skipped, auto), M3 review 2026-12-02 round 1 and round 2 (demo skipped, auto), M4 review 2026-12-03 round 1 (demo skipped, auto)
