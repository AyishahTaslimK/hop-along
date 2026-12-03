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
| M3 R3 | P3 | (see docs/reviews/M3.md) | Failed delete or Grown-ups settings save gives the parent no sign; needs UX words, the user decides. | Carried. | fixed in this commit |
| M4 R12 | P4 | (see docs/reviews/M4.md) | Storyboard lacks the Named colors capability line. | Carried. | fixed in 054d710 |
| M4 R13 | P4 | (see docs/reviews/M4.md) | DESIGN.md Reduce Motion omits "presses do not scale". | Carried. | fixed in 054d710 |

Fix round 1: R1, R2, R3, M4 R12, M4 R13 fixed. M3 R3 fixed later with the user's words (see Final report).
The final report is written after round 2 of the final review.

## Round 2

Head 649eaad. Tests 234 passed, `flutter analyze` clean. No emulator or
release build (D: about 2.5 GB free).

| ID | Check | Status |
| --- | --- | --- |
| R1 | `_startSession` catches `StorageException`; `_apply` sets `_doc` (and emits on `changes`) before the write, so the session is in memory and the next write (whole doc) saves it. Read-only: `_apply` skips the write, unchanged. Delete: start still waits in `_afterDelete`; a delete after an unsaved start empties sessions as before. Queue order kept (writes chained on `_queue`; the failed write is swallowed there). Finish/daily limit see the in-memory session as they would a saved one; no duplicate (doc is rewritten whole, sessions by id). JsonFileStore wraps every `FileSystemException` as `StorageException`, so the catch covers real I/O. Both new tests in test/review/final_review_test.dart fail on the pre-fix repository (checked: 0 passed, 2 failed) and pass on head. | confirmed fixed |
| R2 | The three labels in all_done_screen.dart and parent_gate_sheet.dart match the new UX.md Accessibility lines word for word. | confirmed fixed |
| R3 | Four new tests in test/architecture_test.dart. Scratch files with `DateTime.now()`, `dart:io` and Flutter imports in domain, a plugin and `dart:io` in ui, `Color(0x`, `fontSize: 12`, `EdgeInsets.all(8)` made all four fail; removed after. Paths are normalised (`\` to `/`), and `lib/features/*/domain/` matches the 7 real domain files. Small gaps are R4. | confirmed fixed |
| M4 R12 | Storyboard `<dependencies>` has the Named colors capability. | confirmed fixed |
| M4 R13 | DESIGN.md Reduce Motion says presses no longer scale. | confirmed fixed |

New finding:

| ID | P | Where | Finding | Failure scenario | Status |
| --- | --- | --- | --- | --- | --- |
| R4 | P4 | test/architecture_test.dart:56-63, 98-117 | The raw-value scan misses `Color.fromARGB`/`fromRGBO`, `EdgeInsetsDirectional`, `SizedBox(height: 16)`, `Radius.circular(8)`, any number after the first `EdgeInsets` argument, and a `DateTime.now` tear-off. None occur in lib today (grep). | A later raw spacing number slips past the test; only review would catch it. Optional: add those patterns. | open |

Round 2 result: open P0 0, P1 0, P2 0, P3 1 (M3 R3, the user's decision
on words), P4 1 (R4). The final review is closed.

## Final report

Hop Along is a phone app for children aged 3 to 5 (Android and iPhone,
one Flutter codebase). It offers five short animal moves a day, a
sticker for finishing, and a small Grown-ups corner. Everything stays on
the phone: no internet, accounts, ads or tracking. 234 automated tests
pass and the code checker finds no issues.

### What was built

- **M0 Setup:** the app skeleton; colours, type and spacing in light and
  dark; all 30 animal drawings.
- **M1 Core loop:** Go starts five moves. Each move has a picture, a
  spoken prompt and a timer ring, with pause, skip and stop (stop asks
  first). Finishing earns a sticker, which is still there after the app
  closes. The sticker book holds all 30 animals.
- **M2 First run and grown-ups:** a safety note on first use (Go is
  locked until the parent taps OK). A Grown-ups gate: hold a button for
  3 seconds, then answer a sum. Delete all progress, after which the note
  shows again.
- **M3 Limits and space:** a daily limit (the animals sleep until
  midnight), Sessions per day, Space size (Small room leaves out big
  moves), and Music on or off.
- **M4 Store ready:** the app icon and launch screen; screen-reader
  labels, very large text and Reduce Motion; store privacy answers
  (docs/store/privacy.md); no phone permissions; release build settings.

### PRD coverage

Every PRD requirement (FR-1 to FR-10, P0 and P1) and every promise
(privacy, accessibility, music decision) has a story, and each acceptance
line a computer can check has an automated test. Still waiting:
- End-to-end runs for FR-2, FR-5 and FR-6 (DEV-4).
- Real-phone checks for FR-3 (DEV-2, DEV-3).
- Store privacy forms (STORE-1, STORE-2).
- TalkBack and large-text screenshots (DEV-14, DEV-16).
- The under-1-second start time (DEV-15).

A failed save never blocks the child. A damaged progress file is set
aside, never overwritten.

### Open findings

Only one, optional. (M3 R3, the parent save-error notice, is now fixed: a failed or refused delete or Grown-ups save shows a short notice on the Grown-ups screen only, with the words you approved in docs/UX.md.)


- R4 (P4): the automatic style check could catch more kinds of raw
  sizes. None are in the code today.

### Waiting for you (exact steps in docs/deferred/)

Real phone or Mac (DEVICE.md):
- DEV-1: Run the app on an iPhone simulator, light and dark.
- DEV-2: Move card on an Android phone: readable from 3 m, cheer volume, screen stays on.
- DEV-3: The same move-card check on an iPhone.
- DEV-4: Run the two end-to-end tests on the emulator.
- DEV-5: M1 screenshots (move card, all done, sticker book).
- DEV-6: The full flow on an iPhone.
- DEV-7: Spoken prompts in an Indian English voice, offline.
- DEV-8: iPhone Stop alert style (done).
- DEV-9: M2 screenshots (safety note, gate, Grown-ups, delete).
- DEV-10: Gate sheet and delete alert on an iPhone.
- DEV-11: M3 screenshots (resting home, settings).
- DEV-12: M3 settings and daily limit on an iPhone.
- DEV-13: Launcher icon and launch screen on Android and iPhone.
- DEV-14: Every screen at the largest text size, light and dark.
- DEV-15: Cold start time on a mid-range Android phone (target under 1 s).
- DEV-16: TalkBack walk-through of a full session.
- DEV-17: Release build and the core loop on the emulator.

Store accounts or your choices (STORE.md):
- STORE-1: Apple App Privacy label ("Data Not Collected"), Kids Category.
- STORE-2: Play Data safety, target audience, Designed for Families.
- STORE-3: Put the privacy policy on a public page.
- STORE-4: Content rating questionnaires.
- STORE-5: Store screenshots.
- STORE-6: Choose a support email.
- STORE-7: Create the Android upload key (never commit it).
- STORE-8: Upload to Play internal testing.
- STORE-9: Upload to TestFlight (needs a Mac).

A person (MANUAL.md):
- MAN-1: Try all 30 moves with a child aged 3 to 5.

Stuck: none.

### Disk space

Drive D has about 2.5 GB free. That was too little for the emulator
screenshots, the end-to-end runs and the release build, so they were
deferred. Free about 10 GB on D and they can all run (DEV-4, DEV-5,
DEV-9, DEV-11, DEV-13, DEV-14, DEV-17, STORE-5).

### Next

Set up the store accounts and work through STORE-1 to STORE-9. Before a
release, run the device checks above.
