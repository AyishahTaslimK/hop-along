# Hop Along: UX

Words here are final copy. Terms follow `docs/GLOSSARY.md`. Moves are in
`docs/MOVES.md`.

## Screens

| Id | Place | Reached from |
| --- | --- | --- |
| home | Root screen (no tabs) | App launch, Bye on all-done, back from stickers and parent |
| safety-note | Modal sheet. First run: cannot be swiped away. From parent: swipe or OK closes | First launch, after delete, "Read the safety note" in parent |
| move-card | Pushed full screen, back gesture disabled (Stop button instead) | Go on home, then itself ×5 |
| stop-confirm | Alert on move-card | Stop button |
| all-done | Pushed, replaces the move-card stack | After the 5th move finishes or is skipped |
| stickers | Pushed | Stickers button on home |
| parent-gate | Modal sheet | Grown-ups button on home |
| parent | Pushed after the gate | Gate passed |
| delete-confirm | Alert on parent | Delete all progress |

Global rules:
- Portrait only. One shared design for iOS and Android, with platform back
  (iOS swipe-back and chevron, Android system back) and platform sheet and
  alert shapes.
- Child targets 72 pt or larger: Go, Start, Skip, Bye, sticker cells.
  Grown-up targets 44 pt / 48 dp.
- Every prompt is spoken (on-device TTS, en-IN) and also shown as text.
- No scores, no timers that say "faster", no losing words anywhere.
- Reduce Motion: animal loops show the first frame, still; the ring
  still empties (it is information, not decoration).

## Flow A: First run

UX:
- Mode: Onboard (one sheet, once)
- Flow: First launch -> safety-note sheet (cannot be dismissed) -> OK -> home with Go -> Go -> first move-card. Way back: none needed before OK; after OK, every later screen returns to home.
- Place: safety-note is a modal sheet over home; home is visible but dimmed behind it, and Go is not reachable until OK.
- States:
  - First run: sheet shows, swipe-down and scrim tap do nothing, Android back does nothing.
  - Reopened from parent: same content, swipe-down, scrim tap, back and OK all close it.
  - After delete all progress: behaves as first run.
  - Largest text: lines wrap, OK stays pinned at the bottom, sheet scrolls.
- Words:
  - Title "Before you start"
  - Line 1 "Clear a space." (icon: open floor)
  - Line 2 "Prop the phone up." (icon: phone on shelf)
  - Line 3 "Stay nearby." (icon: grown-up and child)
  - Small print "Every move is safe on a hard floor with bare feet or socks with grip."
  - Button "OK"
- Accessibility: sheet announced as dialog "Before you start"; reading order title, three lines, small print, OK. OK 56 pt tall, full width.

## Flow B: Do today's moves

### home

UX:
- Mode: Operate (root)
- Flow: home -> Go -> move-card 1 ... 5 -> all-done -> Bye -> home. Way back: Stop on any move-card (with alert), Bye on all-done.
- Place: root screen. Go is the one primary action, centred in the lower half. Stickers is a large secondary button under it. Grown-ups is a small text button top-right.
- States:
  - Ready: animal parade (today's five animals bob in a row across the top half), Go button.
  - Resting (daily limit reached): Go is replaced by the parade asleep (eyes closed, "z z" floats), message below. Stickers still works.
  - Session left unfinished (app killed): nothing special; Go starts a fresh session.
  - Largest text: parade shrinks to three animals, Go keeps 72 pt height, labels wrap.
- Words:
  - Title "Hop Along"
  - Button "Go" (spoken label "Go, start today's moves")
  - Button "Stickers" with sticker count badge "7"
  - Button "Grown-ups"
  - Resting "The animals are resting. Come back tomorrow."
  - Resting second line (only if sessionsPerDay > 1) "You did all of today's moves."
- Accessibility: parade is one decorative image, label "Today's animals: frog, flamingo, bear, giraffe, duck". Go 168 pt circle. Grown-ups 44 pt.

### move-card

UX:
- Mode: Operate (one move at a time)
- Flow: card opens -> prompt spoken once -> Start -> ring counts 20 to 0 -> cheer -> next card (ready). Skip at any time -> next card, no cheer. Way back: Stop (top-left) -> stop-confirm.
- Place: full-screen push. Top: Stop (left), progress dots (centre). Middle: looping animal on a sun disc, prompt text. Bottom half: countdown ring with Start inside it while ready; Skip under the ring.
- States:
  - Ready: ring full, centre shows "20" and Start button; animal loops; prompt spoken once.
  - Moving: ring empties clockwise, seconds count down in the middle in huge digits (readable from 3 m), Start hidden, music loop plays (if on), screen stays awake.
  - Finished: ring fills with sun colour, "Well done" bursts, cheer plays, 2 s, then the next move-card slides in at Ready. After move 5, all-done.
  - Paused (app went to background or a call came): ring frozen at the remaining seconds, music stopped, centre shows the seconds and Start; label "Paused". Start resumes the remaining time.
  - Sound off (media volume 0, first card of a session only): banner at top "Turn the sound up so you can hear the animals." with icon; it does not block Start.
  - Speech unavailable: prompt text still shows; nothing else changes.
  - Largest text: prompt wraps to three lines max, ring shrinks to 60% of width, digits stay at least 96 pt.
- Words:
  - Prompt per move from docs/MOVES.md, e.g. "Hop like a frog!"
  - Button "Start"
  - Button "Skip"
  - Button "Stop"
  - Finished "Well done"
  - Paused "Paused"
  - Progress label (spoken only) "Move 2 of 5"
  - Banner "Turn the sound up so you can hear the animals."
- Accessibility: Start 96 pt circle inside the ring; Skip 72 pt pill; Stop 48 pt. Ring has label "20 seconds left" updating every 5 s (not every second). Progress dots: done dot filled with a tick, skipped dot hollow with a dash, current dot larger; colour is never the only signal.

### stop-confirm

UX:
- Place: alert on move-card. Pauses the countdown while open.
- Words: title "Stop today's moves?", body "Moves you finished are kept.", buttons "Keep moving" (default) and "Stop" (destructive style).
- Flow: Stop -> home, session saved as unfinished (no sticker, does not count toward the limit). Keep moving -> card back in its state (Paused if it was moving).

### all-done

UX:
- Mode: Celebrate (end of session)
- Flow: last move ends -> all-done -> sticker pops in, cheer -> Bye -> home. Way back: Bye only (system back also goes home).
- Place: pushed, replaces the move stack so back cannot return to a move.
- States:
  - Sticker earned (3+ moves done): big sticker of the animal spins in, name under it, spoken "You got the frog sticker".
  - Too few moves (under 3 done): the five animals wave; no sticker. Spoken "Good try. Try again later for a sticker."
  - Sticker book complete (all 30 owned before this session): all 30 tiny stickers burst in a circle; no new sticker.
  - Just completed the book (this sticker was number 30): sticker earned state, plus second line "Your sticker book is full."
- Words:
  - Title "Well done"
  - Earned "You got the Frog sticker"
  - Too few "Good try. Try again later for a sticker."
  - Complete "Sticker book complete. You have all 30 animals."
  - Full now "Your sticker book is full."
  - Button "Bye"
- Accessibility: sticker image label "Frog sticker". Bye 72 pt, full width, bottom. Screen-reader-only labels (not visible text): the five waving animals are one image labelled "Today's animals wave"; on the book-complete screen the sticker grid image is labelled "All 30 animal stickers".

### stickers

UX:
- Mode: Browse
- Flow: home -> Stickers -> grid -> back. Way back: back chevron / system back.
- Place: pushed. Grid of 30, 3 columns, scrolls.
- States:
  - Empty (0 earned): every cell a grey silhouette, message on top "No stickers yet. Do today's moves to get one."
  - Some: earned cells in full colour with the name; others grey silhouettes with "?".
  - All 30: all in colour, banner "All 30 animals. Well done."
  - Largest text: 2 columns, names wrap.
- Words: title "Sticker book", count "7 of 30", empty "No stickers yet. Do today's moves to get one.", full "All 30 animals. Well done."
- Accessibility: each cell is a button 100 pt+, label "Frog sticker" or "Not earned yet". Tapping an earned sticker makes the animal do its loop once and says its name; tapping an unearned one does nothing but a soft wiggle.

## Flow C: Settings

### parent-gate

UX:
- Mode: Guard
- Flow: Grown-ups -> gate sheet -> hold 3 s -> sum -> right answer -> parent. Way back: Close on the sheet, swipe down, system back.
- Place: modal sheet.
- States:
  - Hold: one round button 88 pt, ring fills over 3 s while pressed.
  - Released early: ring drains back, text "Keep holding for 3 seconds."
  - Sum: "What is 12 + 7?", answer box, number pad 0–9, delete, Check.
  - Wrong answer: shakes once, new sum, text "Not quite. Try this one."
  - Right answer: sheet closes, parent pushes.
- Words: title "For grown-ups", hold "Press and hold for 3 seconds", early "Keep holding for 3 seconds.", sum "What is 12 + 7?", button "Check", wrong "Not quite. Try this one.", button "Close".
- Accessibility: hold button label "Press and hold for 3 seconds"; screen-reader users get the same hold via long press. Number keys 64 pt. Screen-reader-only label (not visible text): the answer boxes read "Your answer", or "Your answer" followed by the digits typed so far.

### parent

UX:
- Mode: Configure
- Flow: parent -> change a setting (saved at once) -> back to home. Way back: back chevron / system back; every setting change is reversible except delete, which confirms.
- Place: pushed screen, grouped list.
- States: content only. Saved instantly, no Save button.
- Words:
  - Title "Grown-ups"
  - Group "Space"; options "Small room" / "Big room or outdoors"; helper "Small room leaves out running and big jumps."
  - Group "Today's moves"; row "Sessions per day" with choices "1", "2", "3"; helper "After this many, the animals rest until tomorrow."
  - Group "Sound"; switch "Music during moves"
  - Group "Safety"; row "Read the safety note"
  - Group "Progress"; destructive row "Delete all progress"
  - Footer "No data leaves this phone. No accounts, no ads."
  - Notice (SnackBar, bottom of this screen only, never on a child screen) when a setting could not be saved or was refused (read-only): "Couldn't save. Please try again." The control keeps the stored value.
- Accessibility: segmented controls labelled with group name; all rows 48 pt+. The notice is a SnackBar, so screen readers announce it (live region).

### delete-confirm

UX:
- Place: alert on parent.
- Words: title "Delete all progress?", body "All stickers will be removed. This cannot be undone.", buttons "Cancel" (default) and "Delete" (destructive).
- Flow: Delete -> stickers and sessions removed, settings kept except safety note -> home with the safety-note sheet (first-run behaviour). Cancel -> parent unchanged.
- Failure: delete could not be saved or was refused (read-only) -> stay on parent, nothing changes, notice (SnackBar on parent) "Couldn't delete. Please try again." The safety note does not reset.
