# State

Next: prd-review M3 (round 2), Opus, medium

Mode: auto
Phase: build
Milestone: M3
Base: 6888c9b
Loop: M3 fix round done: R1 P2 fixed (22d2004); R2, R4, R5 P3 and R6, R7 P4 fixed (7c9814a). R3 P3 stays open (needs UX words for a failed delete). 142 tests pass, lint clean. Emulator offline: screenshots stay deferred (DEV-11, DEV-12). Note: a doc listener must not invalidate a provider that home watches (it looped); todayProvider reads the clock again when the doc changes; home re-arms a midnight timer.
Deferred: device 12, store 0, manual 1, stuck 0
Read first: docs/reviews/M3.md
Open findings: P0 0, P1 0, P2 0, P3 1 (M3 R3), P4 0
Gates: questions 2026-12-01, prototype 2026-12-02, plan auto 2026-12-02, M1 review 2026-12-02 (demo skipped, auto), M2 review 2026-12-02 round 1 and round 2 (demo skipped, auto), M3 review 2026-12-02 round 1 (demo skipped, auto)
