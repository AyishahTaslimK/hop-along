# State

Next: prd-build M3, Sonnet, medium (fix round)

Mode: auto
Phase: build
Milestone: M3
Base: 6888c9b
Loop: M3 reviewed (docs/reviews/M3.md): R1 P2 open (no floating "z" on the resting parade); R2, R3 (carried from M2), R4, R5 P3; R6, R7 P4. Fix R1 first; P3/P4 optional. 133 tests pass, lint clean. Emulator offline: screenshots stay deferred (DEV-11, DEV-12). Note: a doc listener must not invalidate a provider that home watches (it looped); todayProvider reads the clock again when the doc changes.
Deferred: device 12, store 0, manual 1, stuck 0
Read first: docs/reviews/M3.md, docs/STORIES.md M3 (S-011), DESIGN.md (AnimalView, motion), docs/ARCHITECTURE.md
Open findings: P0 0, P1 0, P2 1 (M3 R1), P3 4 (M3 R2, R3, R4, R5), P4 2 (M3 R6, R7)
Gates: questions 2026-12-01, prototype 2026-12-02, plan auto 2026-12-02, M1 review 2026-12-02 (demo skipped, auto), M2 review 2026-12-02 round 1 and round 2 (demo skipped, auto), M3 review 2026-12-02 round 1 (demo skipped, auto)
