# Review final

Whole app, base 4286acc, head 3f65484. Tests 228 passed, `flutter analyze`
clean. No emulator or release build (D: about 2.5 GB free): flows were
checked by reading the code end to end and by scratch widget tests on the
real app with fakes. No demo (auto mode). Critique not re-run (no new
screenshots possible; see DEV-5, DEV-9, DEV-11, DEV-14).

## What was checked

- **Coverage:** every PRD requirement FR-1 to FR-10 maps to a story in
  docs/STORIES.md Coverage, and each unit/widget acceptance line has a
  test. The `[e2e]` lines (FR-2, FR-5, FR-6) exist as
  `integration_test/core_loop_test.dart` and `sticker_persists_test.dart`
  but have never run (DEV-4, DEV-17). `[shot]` and `[device]` lines are
  deferred rows.
- **Flow end to end:** first run, safety note (Go and Grown-ups locked
  until OK), Go, 5 moves (timer, pause, skip, stop), all-done sticker,
  daily limit (rest, midnight re-arm), Grown-ups gate, settings, delete
  all (note shows again). Each step hands on correctly, except Go after a
  failed save (R1).
- **Data safety of hop_along.json:** atomic tmp + rename; kill mid-write
  leaves the old file; a decode error moves the file aside under a unique
  name; a read error is retried 3 times, then the app opens read-only and
  never writes over the file; strict settings saves revert on failure;
  delete is one write and builds a barrier for later changes. One gap: a
  failed save when starting a session (R1).
- **Privacy and security:** main manifest asks for no permission and no
  INTERNET (only debug/profile add it); the plugins (audioplayers_android
  5.3.0, flutter_tts 4.2.5, flutter_volume_controller 2.0.2,
  wakelock_plus 1.8.2, path_provider_android) add no `uses-permission`;
  Info.plist asks for nothing; PrivacyInfo.xcprivacy present; no banned
  package (test/release/dependencies_test.dart); key.properties, *.jks,
  *.keystore ignored and never committed.
- **Architecture:** no `DateTime.now()` outside lib/core/clock; no
  `Random()` outside the provider; domain is pure Dart; ui imports no
  plugin, no dart:io and no store; no raw colours or font sizes outside
  core/theme (animal_view uses sizes proportional to the animal, as
  accepted in earlier reviews). test/architecture_test.dart checks only
  two of these rules (R3).
- **Words:** every on-screen literal is in docs/UX.md or docs/MOVES.md
  except three spoken labels (R2). Debug-only gallery strings ignored.

## Findings

| ID | P | Where | Finding | Failure scenario | Status |
| --- | --- | --- | --- | --- | --- |
| R1 | P2 | lib/features/home/ui/home_screen.dart:146-162; lib/features/session/session_controller.dart:93-97; lib/features/progress/data/progress_repository.dart:211-230 | Go does nothing when the save of the new session fails. `startSession` adds the session to the in-memory doc, the write throws `StorageException`, `SessionController.start` lets it out, `_go` rethrows it as an unhandled async error, and `/move` is never pushed. Every other save in the app (results, finish, safety note) keeps the doc in memory and goes on, as ARCHITECTURE "Errors" says; this one blocks the core loop. Each further tap also adds another phantom open session in memory and re-plans the parade. | Phone storage is full. The child taps Go: nothing happens, again and again; the parade changes animals with each tap. Repro (scratch widget test, fails on head): `pumpHopApp`, then `fakes.store.failWrites = true`, tap the "Go, start today's moves" button, `pumpAndSettle`: router location is `/`, not `/move`. Fix: when the write fails, keep the session in memory and go on (catch `StorageException` in `startSession` or in `start`, log it, return the session; the next write saves it, as for results). Add that test to test/review/final_review_test.dart, plus: after `failWrites = false` and one finished move, the file holds the session. | fixed in 5350ac5 |
| R2 | P3 | lib/features/session/ui/all_done_screen.dart:175, 199; lib/features/parent/ui/parent_gate_sheet.dart:287 | Three screen-reader labels are not in docs/UX.md: "Today's animals wave", "All 30 animal stickers", "Your answer". CLAUDE.md: words on screen come from UX.md exactly. | TalkBack reads words nobody approved; a later UX.md edit misses them. Fix: add the three labels to the matching UX.md Accessibility lines (all-done, gate), or change the code to words already there. | fixed in 5350ac5 |
| R3 | P3 | test/architecture_test.dart:13-45 | The architecture test checks two rules (no cross-feature ui/data import, ui never imports the store). It does not check "only core/clock calls DateTime.now()", "domain is pure Dart", "ui never imports a plugin or dart:io", or "no raw colours or font sizes outside core/theme". All four hold today (grep), but nothing fails if one breaks. | A later change calls `DateTime.now()` in a feature; tests stay green and the daily limit stops being testable with the fixed clock. Fix: add those four checks to the test (import and text scans, art folder and core/theme excepted). | fixed in 054d710 |
| M3 R3 | P3 | (see docs/reviews/M3.md) | Failed delete or Grown-ups settings save gives the parent no sign; needs UX words, the user decides. | Carried. | open |
| M4 R12 | P4 | (see docs/reviews/M4.md) | Storyboard lacks the Named colors capability line. | Carried. | fixed in 054d710 |
| M4 R13 | P4 | (see docs/reviews/M4.md) | DESIGN.md Reduce Motion omits "presses do not scale". | Carried. | fixed in 054d710 |

Fix round 1: R1, R2, R3, M4 R12, M4 R13 fixed. Open: P3 1 (M3 R3, needs UX words).
The final report is written after round 2 of the final review.
