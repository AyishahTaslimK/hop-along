# Hop Along: stories

Source: docs/PRD.md (Decisions in section 11), docs/UX.md, DESIGN.md,
docs/ARCHITECTURE.md. Platforms for every story: Android and iOS (one
Flutter codebase). On this Windows machine `[shot]` and `[e2e]` run on the
Android emulator; the same checks on iOS go to docs/deferred/DEVICE.md
(no Mac, ADR 0006).

`Verify:` says where a story is finally proven: `sim` (emulator and
tests are enough), `sim + device` (also a real phone, deferred row),
`sim + store` (also a store account, deferred row).

## Coverage

| Requirement | Stories |
| --- | --- |
| FR-1 Parent reads the safety note (P0) | S-008 |
| FR-2 Child starts today's moves (P0) | S-003 |
| FR-3 Child does a timed move (P0) | S-004 |
| FR-4 Child skips a move (P0) | S-005 |
| FR-5 Child earns a sticker (P0) | S-006 |
| FR-6 Child looks at the sticker book (P0) | S-007 |
| FR-7 App rests after the daily limit (P1) | S-011, S-013 |
| FR-8 Parent opens the parent corner (P0) | S-009 |
| FR-9 Parent sets the space size (P1) | S-012 |
| FR-10 Parent deletes all progress (P0) | S-010 |
| Decision: music on/off in parent corner | S-014 |
| Promise: privacy, store labels, Kids Category | S-017, S-018 |
| Promise: accessibility (WCAG AA, labels, largest text) | S-016 |
| Promise: first screen < 1 s on mid-range Android | S-016 |

## Milestones

| Milestone | Stories | Done when |
| --- | --- | --- |
| M0 Setup | S-001, S-002 | App launches on the Android emulator with tokens and the animal gallery; tests and lint pass |
| M1 Core loop | S-003 to S-007 | Five moves, a sticker, kill the app, reopen: sticker still there |
| M2 First run and grown-ups | S-008 to S-010 | New parent sees the note, gate opens Grown-ups, delete empties the book |
| M3 Limits and space | S-011 to S-014 | Small room drops big-space moves; after two sessions the animals rest |
| M4 Store ready | S-015 to S-018 | Icon, accessibility pass, release builds, store items listed in docs/deferred/STORE.md |

---

## M0 Setup

### S-001 Developer runs the app skeleton
As the builder, I run the app and see a themed home placeholder, and the
test and lint commands pass, so every later story starts from green.
Screen: home (placeholder)
Platforms: Android, iOS
Acceptance:
- [unit] FakeClock returns the set time and `localDate` "2026-12-02" for 2026-12-02 23:30 local.
- [unit] MemoryStore and JsonFileStore round-trip a ProgressDoc; JsonFileStore writes through a `.tmp` and rename.
- [widget] `pumpHopApp` shows "Hop Along" on a cream background in light and cocoa in dark.
- [shot] App launches on the Android emulator (portrait locked), light and dark.
Tests:
- test/core/clock/clock_test.dart: "localDate uses the local calendar day"
- test/core/storage/doc_store_test.dart: "memory and file stores round-trip a doc"
- test/core/storage/doc_store_test.dart: "file store writes tmp then renames"
- test/app_test.dart: "home placeholder uses theme background in light and dark"
- build-and-verify: emulator screenshots home light and dark
Notes: flutter create --org com.sixthhat --project-name hop_along --platforms android,ios; applicationId and bundle id com.sixthhat.hopalong; minSdk 29, iOS 17; portrait only; packages per docs/ARCHITECTURE.md; date_logic path dependency; test helper fakes from ARCHITECTURE "Test helper"; analysis_options with flutter_lints. Release manifest has no INTERNET permission.
Risky: no
Verify: sim
Status: done

### S-002 Developer sees the design tokens and every animal
As the builder, I open a debug-only Design gallery and see every colour
role, the type ramp, child buttons, the countdown ring, and all 30
animals looping, in light and dark.
Screen: design-gallery (debug only, /gallery route not in release)
Platforms: Android, iOS
Depends: S-001
Acceptance:
- [unit] Every DESIGN.md colour role exists in light and dark `HopTokens` with the exact hex values.
- [widget] AnimalView swaps `<id>_1.svg` and `<id>_2.svg` every 450 ms with a FakeTicker, and holds frame 1 when `MediaQuery.disableAnimations` is true.
- [widget] AnimalView in silhouette mode tints the art with `silhouette` and shows "?".
- [widget] ChildButton and GoButton are at least 72 pt tall and have semantic labels.
- [shot] Gallery in light and dark on the emulator; all 30 animals render (no blank tiles).
Tests:
- test/core/theme/tokens_test.dart: "light and dark roles match DESIGN.md"
- test/core/widgets/animal_view_test.dart: "swaps frames every 450 ms"
- test/core/widgets/animal_view_test.dart: "holds frame 1 under reduce motion"
- test/core/widgets/animal_view_test.dart: "silhouette shows tinted art and a question mark"
- test/core/widgets/child_button_test.dart: "child buttons are 72 pt or taller with labels"
- build-and-verify: gallery screenshots light and dark
Notes: assets/animals already exist (node tools/build-art.js); add `assets/animals/` to pubspec. No raw colours outside lib/core/theme.
Risky: no
Verify: sim
Status: done

---

## M1 Core loop

### S-003 Child starts today's moves
As a child, I tap the big Go and the first animal appears and says its
prompt.
Screen: home -> move-card
Platforms: Android, iOS
Depends: S-002
Acceptance:
- [unit] A session has 5 moves, one from each skill group (balance, jump, crawl, stretch, cross-body), when the space setting allows.
- [unit] No move repeats from the previous session while others are available.
- [unit] Go saves a new open session with today's localDate before the move-card shows.
- [widget] Home shows the animal parade (today's five animals), Go, Stickers with count, and Grown-ups.
- [e2e] Tap Go, first move-card shows with the prompt text.
Tests:
- test/features/moves/domain/session_planner_test.dart: "five moves, one per skill group"
- test/features/moves/domain/session_planner_test.dart: "avoids last session's moves when others exist"
- test/features/progress/data/progress_repository_test.dart: "startSession saves an open session for today"
- test/features/home/home_screen_test.dart: "home shows parade, Go, Stickers and Grown-ups"
- integration_test/core_loop_test.dart: "tap Go shows the first move card"
UX:
- Mode: Operate (root)
- Flow: home -> Go -> move-card 1 ... 5 -> all-done -> Bye -> home. Way back: Stop on any move-card (with alert), Bye on all-done.
- Place: root screen. Go is the one primary action, centred in the lower half. Stickers is a large secondary button under it. Grown-ups is a small text button top-right.
- States:
  - Ready: animal parade (today's five animals loop in one row across the top half), Go button.
  - Resting (daily limit reached): built in S-011.
  - Session left unfinished (app killed): nothing special; Go starts a fresh session.
  - Largest text: parade shrinks to three animals, Go keeps 72 pt height, labels wrap.
- Words: title "Hop Along"; button "Go" (spoken label "Go, start today's moves"); button "Stickers" with count badge "7"; button "Grown-ups".
- Accessibility: parade is one decorative image, label "Today's animals: frog, flamingo, bear, giraffe, duck". Go 168 pt circle with halo. Grown-ups 44 pt.
Risky: no
Verify: sim
Status: done

### S-004 Child does a timed move
As a child, I tap Start, move for 20 seconds while the big ring counts
down, and hear a cheer at the end; the next animal waits for Start.
Screen: move-card
Platforms: Android, iOS
Depends: S-003
Acceptance:
- [unit] Timer runs 20 s from Start and then marks the move done.
- [unit] Timer pauses when the app goes to background and does not finish by itself; Start resumes the remaining time.
- [unit] A 3 s gap between ticks still ends the move at 20 s of clock time, not 23 s.
- [unit] The done result is saved before the cheer plays.
- [widget] Prompt is spoken once when the card opens and the cheer plays at the end (fake speech and sound).
- [widget] Wake lock is on only while the move-card is open; music plays only while moving and only if music is on.
- [widget] With media volume 0, the first card shows "Turn the sound up so you can hear the animals." and Start still works.
- [shot] Move-card ready, moving, finished, paused, sound-off; light and dark; largest text keeps Start and Skip on screen.
- [device] Countdown and cheer are clear from 3 m on a real phone; screen stays awake for the whole 20 s.
Tests:
- test/features/session/domain/move_timer_test.dart: "runs 20 s from Start then finishes"
- test/features/session/domain/move_timer_test.dart: "pauses when backgrounded and does not finish by itself"
- test/features/session/domain/move_timer_test.dart: "Start resumes the remaining time"
- test/features/session/domain/move_timer_test.dart: "a 3 s gap between ticks still ends at 20 s"
- test/features/session/ui/session_controller_test.dart: "result is saved before the cheer"
- test/features/session/ui/move_card_screen_test.dart: "prompt spoken once and cheer at the end"
- test/features/session/ui/move_card_screen_test.dart: "wake lock and music follow the move"
- test/features/session/ui/move_card_screen_test.dart: "sound off banner on the first card"
- build-and-verify: move-card states screenshots
- docs/deferred/DEVICE.md row: 3 m readability, cheer volume, screen awake (Android phone; iPhone later)
UX:
- Mode: Operate (one move at a time)
- Flow: card opens -> prompt spoken once -> Start -> ring counts 20 to 0 -> cheer -> next card (ready). Skip at any time -> next card, no cheer. Way back: Stop (top-left) -> stop-confirm.
- Place: full-screen push. Top: Stop (left), progress dots (centre). Middle: looping animal on a sun disc (58% of width), prompt text. Bottom half: countdown ring with Start inside it while ready; Skip under the ring.
- States:
  - Ready: ring full, centre shows Start; animal loops; prompt spoken once.
  - Moving: ring empties clockwise, seconds count down in huge digits (readable from 3 m), Start hidden, music loop plays (if on), screen stays awake.
  - Finished: ring fills with sun colour, "Well done" bursts, cheer plays, 2 s, then the next move-card slides in at Ready. After move 5, all-done.
  - Paused (app went to background or a call came): ring frozen at the remaining seconds, music stopped, centre shows "Paused", Start and the seconds. Start resumes the remaining time.
  - Sound off (media volume 0, first card of a session only): banner at top "Turn the sound up so you can hear the animals." with a drawn speaker icon; it does not block Start.
  - Speech unavailable: prompt text still shows; nothing else changes.
  - Largest text: prompt capped at 1.1× and 3 lines, animal shrinks to 30%, ring to 60%, digits stay at least 96 pt.
- Words: prompt per move from docs/MOVES.md; buttons "Start", "Skip", "Stop"; finished "Well done"; paused "Paused"; progress label (spoken only) "Move 2 of 5"; banner "Turn the sound up so you can hear the animals."
- Accessibility: Start 96 pt circle inside the ring; Skip 72 pt pill; Stop 48 pt. Ring label "20 seconds left" updating every 5 s. Progress dots: done = filled with tick, skipped = hollow with dash, current larger; colour never the only signal.
Notes: sounds from `node tools/build-sounds.js` (ADR 0005): write the script in this story, music loop quiet and seamless, cheer under 1.5 s. Speech: flutter_tts, language en-IN, prefer an installed offline voice.
Risky: yes
Verify: sim + device
Status: done

### S-005 Child skips or stops
As a child who cannot do a move, I tap Skip and the next animal appears
with no cheer and no penalty; a grown-up can Stop the whole session.
Screen: move-card, stop-confirm
Platforms: Android, iOS
Depends: S-004
Acceptance:
- [widget] Skip goes to the next card without the cheer.
- [unit] A skipped move is saved as skipped, not done.
- [widget] Stop pauses the timer and shows "Stop today's moves?" with "Keep moving" and "Stop"; Keep moving returns to the card paused.
- [unit] Stop keeps finished results, gives no sticker, and the session does not count toward the daily limit.
- [widget] Android system back on the move-card opens the stop alert instead of leaving.
Tests:
- test/features/session/ui/move_card_screen_test.dart: "skip moves on without the cheer"
- test/features/session/ui/session_controller_test.dart: "skipped move is saved as skipped"
- test/features/session/ui/move_card_screen_test.dart: "stop alert pauses and keep moving resumes paused"
- test/features/session/ui/session_controller_test.dart: "stopped session keeps results and gives no sticker"
- test/features/session/ui/move_card_screen_test.dart: "system back opens the stop alert"
UX:
- Place: alert on move-card. Pauses the countdown while open.
- Words: title "Stop today's moves?", body "Moves you finished are kept.", buttons "Keep moving" (default) and "Stop" (destructive style).
- Flow: Stop -> home, session saved as unfinished (no sticker, does not count toward the limit). Keep moving -> card back in its state (Paused if it was moving).
- Skip: "Skip" pill under the ring, 72 pt; skipped dot hollow with a dash.
Risky: no
Verify: sim
Status: done

### S-006 Child earns a sticker
As a child who finished five moves, I see a new animal sticker spin in
and tap Bye to go home.
Screen: all-done
Platforms: Android, iOS
Depends: S-005
Acceptance:
- [unit] A session with 3 or more moves done gives exactly one sticker not owned yet, preferring an animal done in that session.
- [unit] A session with fewer than 3 done gives no sticker and the "Good try. Try again later for a sticker." message.
- [unit] Finishing a session twice gives one sticker; finishedAt and the sticker are saved in one write.
- [unit] With all 30 owned, all-done shows "Sticker book complete. You have all 30 animals." and gives none.
- [widget] All-done replaces the move stack: back goes home, not to a move.
- [e2e] Finish five moves, see a new sticker.
- [shot] Earned, too few, book complete, just filled; light and dark.
Tests:
- test/features/progress/domain/sticker_rule_test.dart: "3 done gives exactly one unowned sticker"
- test/features/progress/domain/sticker_rule_test.dart: "2 done gives none"
- test/features/progress/domain/sticker_rule_test.dart: "prefers an animal done in the session"
- test/features/progress/domain/sticker_rule_test.dart: "all 30 owned gives none"
- test/features/progress/data/progress_repository_test.dart: "finishing twice gives one sticker"
- test/features/session/ui/all_done_screen_test.dart: "back from all-done goes home"
- integration_test/core_loop_test.dart: "finish five moves and see a new sticker"
- build-and-verify: all-done states screenshots
UX:
- Mode: Celebrate (end of session)
- Flow: last move ends -> all-done -> sticker pops in, cheer -> Bye -> home. Way back: Bye only (system back also goes home).
- Place: pushed, replaces the move-card stack so back cannot return to a move.
- States:
  - Sticker earned (3+ moves done): big sticker spins in on a sun-ray disc, name under it, spoken "You got the frog sticker".
  - Too few moves (under 3 done): the five animals wave; no sticker. Spoken "Good try. Try again later for a sticker."
  - Sticker book complete (all 30 owned before this session): all 30 tiny stickers burst in a circle; no new sticker.
  - Just completed the book (this sticker was number 30): earned state plus "Your sticker book is full."
- Words: title "Well done"; earned "You got the Frog sticker"; too few "Good try. Try again later for a sticker."; complete "Sticker book complete. You have all 30 animals."; full now "Your sticker book is full."; button "Bye".
- Accessibility: sticker image label "Frog sticker". Bye 72 pt, full width, bottom.
Risky: yes
Verify: sim
Status: done

### S-007 Child looks at the sticker book
As a child, I open Stickers and see the animals I have earned in colour,
and the rest as "?" shapes, even after the app was closed.
Screen: stickers
Platforms: Android, iOS
Depends: S-006
Acceptance:
- [unit] Stickers reload after the store is closed and reopened.
- [unit] A corrupt progress file opens as empty and is kept aside as hop_along.corrupt.json.
- [widget] Earned cells show the animal and name; others the silhouette and "?" with label "Not earned yet"; tapping an earned one says its name.
- [e2e] Kill and relaunch: sticker still there.
- [shot] Empty, some, all 30; light and dark; largest text uses 2 columns.
Tests:
- test/features/progress/data/progress_repository_test.dart: "reload after close keeps stickers"
- test/features/progress/data/progress_repository_test.dart: "corrupt file opens as empty and is kept aside"
- test/features/stickers/stickers_screen_test.dart: "earned in colour, others silhouette with question mark"
- integration_test/sticker_persists_test.dart: "sticker survives kill and relaunch"
- build-and-verify: sticker book screenshots
UX:
- Mode: Browse
- Flow: home -> Stickers -> grid -> back. Way back: back chevron / system back.
- Place: pushed. Grid of 30, 3 columns, scrolls.
- States:
  - Empty (0 earned): every cell a silhouette, message on top "No stickers yet. Do today's moves to get one."
  - Some: earned cells in full colour with the name; others silhouettes with "?".
  - All 30: all in colour, banner "All 30 animals. Well done."
  - Largest text: 2 columns, names wrap.
- Words: title "Sticker book", count "7 of 30", empty "No stickers yet. Do today's moves to get one.", full "All 30 animals. Well done."
- Accessibility: each cell is a button 100 pt+, label "Frog sticker" or "Not earned yet". Tapping an earned sticker plays its loop once and says its name; tapping an unearned one gives a soft wiggle.
Risky: yes
Verify: sim
Status: done

---

## M2 First run and grown-ups

### S-008 Parent reads the safety note
As a parent opening the app for the first time, I see three short set-up
lines and tap OK before my child can start.
Screen: safety-note
Platforms: Android, iOS
Depends: S-003
Acceptance:
- [unit] Note shows on the first launch only, until OK is tapped (safetyNoteSeen saved).
- [widget] Go is not reachable before OK: swipe-down, scrim tap and system back do nothing on first run.
- [widget] Opened from Grown-ups ("Read the safety note") it closes with OK, swipe, scrim or back.
- [shot] Note in light, dark, largest text (OK stays pinned, sheet scrolls).
Tests:
- test/features/safety/safety_note_test.dart: "shows on first launch only until OK"
- test/features/safety/safety_note_test.dart: "Go is not reachable before OK"
- test/features/safety/safety_note_test.dart: "from Grown-ups it can be dismissed"
- build-and-verify: safety note screenshots
UX:
- Mode: Onboard (one sheet, once)
- Flow: First launch -> safety-note sheet (cannot be dismissed) -> OK -> home with Go -> Go -> first move-card.
- Place: modal sheet over home, sized to content; home dimmed behind it.
- States: first run (locked); reopened from Grown-ups (dismissible); after delete all progress (first-run behaviour); largest text (lines wrap, OK pinned, sheet scrolls).
- Words: title "Before you start"; "Clear a space." (icon open floor); "Prop the phone up." (icon phone on shelf); "Stay nearby." (icon grown-up and child); small print "Every move is safe on a hard floor with bare feet or socks with grip."; button "OK".
- Accessibility: announced as dialog "Before you start"; order title, three lines, small print, OK. OK 56 pt tall, full width.
Risky: no
Verify: sim
Status: done (screenshots deferred, see DEVICE.md)

### S-009 Parent opens the grown-ups corner
As a parent, I press and hold for 3 seconds, answer a sum, and reach the
Grown-ups screen; my child cannot.
Screen: parent-gate -> parent
Platforms: Android, iOS
Depends: S-003
Acceptance:
- [widget] Releasing the hold before 3 s does not open the sum and shows "Keep holding for 3 seconds."
- [unit] GateSum gives two-number additions (10–19 plus 2–9) from a seeded Random.
- [unit] A wrong answer shows a new sum and "Not quite. Try this one."; a right answer opens parent.
- [widget] Close, swipe and system back close the gate.
- [shot] Hold, released early, sum, wrong answer; Grown-ups screen; light and dark.
Tests:
- test/features/parent/parent_gate_test.dart: "releasing early does not open the sum"
- test/features/parent/domain/gate_sum_test.dart: "sums are 10-19 plus 2-9"
- test/features/parent/parent_gate_test.dart: "wrong answer gives a new sum, right answer opens Grown-ups"
- test/features/parent/parent_gate_test.dart: "close, swipe and back close the gate"
- build-and-verify: gate and Grown-ups screenshots
UX:
- Mode: Guard
- Flow: Grown-ups -> gate sheet -> hold 3 s -> sum -> right answer -> parent. Way back: Close, swipe down, system back.
- Place: modal sheet; parent is a pushed screen, grouped list.
- States: hold (88 pt button, ring fills over 3 s); released early; sum ("What is 12 + 7?", answer box, pad 0–9, delete, Check); wrong answer (shake, new sum); right answer (sheet closes, parent pushes).
- Words: title "For grown-ups"; hold "Press and hold for 3 seconds"; early "Keep holding for 3 seconds."; sum "What is 12 + 7?"; button "Check"; wrong "Not quite. Try this one."; button "Close".
- Grown-ups screen words: title "Grown-ups"; groups "Space", "Today's moves", "Sound", "Safety", "Progress"; footer "No data leaves this phone. No accounts, no ads." (group contents arrive in S-010 to S-014; "Read the safety note" row in this story).
- Accessibility: hold button label "Press and hold for 3 seconds", long press works with a screen reader; number keys 64 pt; rows 48 pt+.
Risky: no
Verify: sim
Status: done (screenshots deferred, see DEVICE.md)

### S-010 Parent deletes all progress
As a parent, I tap Delete all progress, confirm, and every sticker and
session is gone; the safety note shows again.
Screen: parent, delete-confirm
Platforms: Android, iOS
Depends: S-009, S-008
Acceptance:
- [unit] After delete, no stickers or sessions remain, settings stay, and safetyNoteSeen is false.
- [widget] Confirm dialog says "All stickers will be removed. This cannot be undone." with "Cancel" (default) and "Delete" (destructive).
- [widget] Cancel leaves everything; Delete goes home with the locked safety note.
- [shot] Delete alert on both platform styles, light and dark.
Tests:
- test/features/progress/data/progress_repository_test.dart: "deleteAll removes stickers and sessions and resets the note"
- test/features/parent/parent_screen_test.dart: "delete confirm shows the exact words"
- test/features/parent/parent_screen_test.dart: "cancel keeps progress, delete goes home with the note"
- build-and-verify: delete alert screenshots
UX:
- Place: alert on parent (platform-adaptive dialog).
- Words: title "Delete all progress?", body "All stickers will be removed. This cannot be undone.", buttons "Cancel" (default) and "Delete" (destructive). Row "Delete all progress" in group "Progress", destructive colour.
- Flow: Delete -> stickers and sessions removed, settings kept except safety note -> home with the safety-note sheet (first-run behaviour). Cancel -> parent unchanged.
Risky: yes
Verify: sim
Status: done (screenshots deferred, see DEVICE.md)

---

## M3 Limits and space

### S-011 App rests after the daily limit
As a parent, I know that after today's sessions the animals sleep and Go
is gone until tomorrow.
Screen: home (resting)
Platforms: Android, iOS
Depends: S-006
Acceptance:
- [unit] After the set number of finished sessions in one local day (default 2), home is resting; stopped sessions do not count.
- [unit] Go returns on the next local day, including across a daylight-saving change (FakeClock in a DST zone via date_logic).
- [widget] Resting shows the sleeping parade, "The animals are resting. Come back tomorrow." and, when sessions per day > 1, "You did all of today's moves."; Stickers still works.
- [widget] Returning to the app after midnight re-checks the day (app resume).
- [shot] Resting home, light and dark.
Tests:
- test/features/progress/domain/daily_limit_test.dart: "rests after two finished sessions today"
- test/features/progress/domain/daily_limit_test.dart: "stopped sessions do not count"
- test/features/progress/domain/daily_limit_test.dart: "Go returns next local day across DST"
- test/features/home/home_screen_test.dart: "resting shows sleeping parade and words"
- test/features/home/home_screen_test.dart: "resume after midnight shows Go again"
- build-and-verify: resting screenshots
UX:
- States: Resting (daily limit reached): Go is replaced by the parade asleep (`_sleep.svg`, floating "z"), message below. Stickers still works.
- Words: "The animals are resting. Come back tomorrow." and (only if sessionsPerDay > 1) "You did all of today's moves."
Risky: yes
Verify: sim
Status: done

### S-012 Parent sets the space size
As a parent in a small flat, I pick Small room and sessions leave out
running and big jumps.
Screen: parent
Platforms: Android, iOS
Depends: S-009
Acceptance:
- [unit] With "small room", sessions never include moves marked big-space, and still have one move per skill group.
- [widget] Space choice "Small room" / "Big room or outdoors" saves at once and survives restart; the home parade updates.
Tests:
- test/features/moves/domain/session_planner_test.dart: "small room never picks big-space moves"
- test/features/parent/parent_screen_test.dart: "space choice saves at once"
UX:
- Group "Space"; options "Small room" / "Big room or outdoors"; helper "Small room leaves out running and big jumps." iOS segmented control, Android segmented buttons with a check. Saved instantly, no Save button.
Risky: no
Verify: sim
Status: done

### S-013 Parent sets sessions per day
As a parent, I choose 1, 2 or 3 sessions a day.
Screen: parent
Platforms: Android, iOS
Depends: S-011, S-009
Acceptance:
- [widget] Row "Sessions per day" with choices "1", "2", "3" (default 2) and helper "After this many, the animals rest until tomorrow." saves at once.
- [unit] Lowering the number below today's finished count makes home rest at once; raising it brings Go back.
Tests:
- test/features/parent/parent_screen_test.dart: "sessions per day saves at once"
- test/features/progress/domain/daily_limit_test.dart: "changing the limit updates resting at once"
UX:
- Group "Today's moves"; row "Sessions per day"; choices "1", "2", "3"; helper "After this many, the animals rest until tomorrow."
Risky: no
Verify: sim
Status: done

### S-014 Parent turns music off
As a parent, I switch off the music; prompts and the cheer still play.
Screen: parent
Platforms: Android, iOS
Depends: S-004, S-009
Acceptance:
- [widget] Switch "Music during moves" (on by default, Switch.adaptive) saves at once.
- [widget] With music off, a move plays no music loop but still speaks the prompt and plays the cheer.
Tests:
- test/features/parent/parent_screen_test.dart: "music switch saves at once"
- test/features/session/ui/move_card_screen_test.dart: "music off still speaks and cheers"
UX:
- Group "Sound"; switch "Music during moves".
Risky: no
Verify: sim
Status: done

---

## M4 Store ready

### S-015 Person sees the app icon and launch screen
Screen: launcher, launch screen
Platforms: Android, iOS
Acceptance:
- [shot] Icon (frog on the warm orange) is clear at 48 px; Android adaptive and themed icon; plain cream launch screen.
- [unit] App name is "Hop Along"; Android applicationId and iOS bundle id are com.sixthhat.hopalong.
Tests:
- build-and-verify: launcher and launch screenshots
- test/app_identity_test.dart: "ids and name match the PRD" (reads android/app/build.gradle.kts and ios/Runner/Info.plist)
Notes: call the app-icon skill.
Risky: no
Verify: sim
Status: done (icon and launch files generated by tools/build-icon.js; screenshots in DEV-13)

### S-016 Every child and grown-up can use every screen
Screen: all
Platforms: Android, iOS
Acceptance:
- [widget] Every tappable control has a semantic label; child targets ≥ 72 pt, grown-up targets ≥ 48 dp (Flutter accessibility guidelines: androidTapTargetGuideline, labeledTapTargetGuideline, textContrastGuideline) on every screen.
- [shot] Every screen at the largest text size, light and dark: nothing clips.
- [device] First screen usable in under 1 s from cold start on a mid-range Android phone (release build).
- [device] TalkBack walk-through of a full session on the real Android phone.
Tests:
- test/a11y/guidelines_test.dart: "every screen meets tap target, label and contrast guidelines"
- build-and-verify: largest-text screenshots of every screen
- docs/deferred/DEVICE.md rows: cold start timing, TalkBack walk-through
Risky: no
Verify: sim + device
Status: done (widget tests; screenshots, cold start and TalkBack in DEV-14 to DEV-16)

### S-017 Store reviewers see a kids app that collects nothing
Screen: store listing
Platforms: Android, iOS
Acceptance:
- [unit] Release Android manifest has no INTERNET permission and no permissions at all except WAKE_LOCK; iOS Info.plist has no usage descriptions.
- [unit] pubspec dependencies are on the allow-list in docs/ARCHITECTURE.md (no analytics, ads or network SDKs).
- [store] Apple privacy label "Data Not Collected", Kids Category 5 and under; Play Data safety "No data collected", Designed for Families, target age 3–5. Listing text and screenshots ready.
Tests:
- test/release/manifest_test.dart: "release manifest asks for nothing but wake lock"
- test/release/dependencies_test.dart: "only allowed packages"
- docs/deferred/STORE.md rows: privacy label, Data safety, Kids Category, Designed for Families, listing
Notes: call the store-ready skill; it writes docs/store/ listing text and the checklist.
Risky: no
Verify: sim + store
Status: done (store tasks in docs/deferred/STORE.md STORE-1 to STORE-6)

### S-018 Testers install the release build
Screen: none (release)
Platforms: Android, iOS
Acceptance:
- [e2e] `flutter build appbundle --release` succeeds; the release APK installs and runs the core loop on the emulator.
- [store] Upload to Play internal testing and TestFlight (user's accounts, user's yes).
Tests:
- integration_test/core_loop_test.dart on a release-mode build (profile mode on emulator)
- docs/deferred/STORE.md rows: signing keys, Play internal track, TestFlight (needs Mac + Apple Developer account)
Risky: no
Verify: sim + store
Status: done (config and tests; release build run in DEV-17, uploads in STORE-7 to STORE-9)

---

## Dropped

- Camera or motion-sensor checking of moves (PRD: not in v1; Later).
- Video of real people (PRD: not in v1).
- Multiplayer, leaderboards, scores (PRD: not in v1; also refused in DESIGN.md).
- Accounts, sync, more than one child (PRD: not in v1).
- Analytics, ads, rating prompts, cross-promotion (privacy promise).
- Tablet layout (PRD: phone only; Later).

## Later

- Motion-sensor hop counting, tablet, more animals (PRD milestone "Later").
