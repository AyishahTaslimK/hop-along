# Hop Along: PRD (SBMA, iOS + Android)

| | |
| --- | --- |
| App name | Hop Along |
| Folder / bundle name | hop-along · com.sixthhat.hopalong |
| Owner | Saran |
| Version · status | v0.1 · Draft |
| Last updated | 2026-11-22 |
| Age group · growth area | 3–5 years · Gross motor skills (balance, coordination, jumping, crawling) |

## 1. Product

- **Pitch:** Hop Along helps children aged 3–5 move their whole body like animals for five minutes so they can build balance, coordination and strength.
- **Problem:** Small children in flats get little active play on school days and rainy days. Parents do not know which movements build which skill, and screen time usually means sitting still.
- **Today they use:** Dance videos (child watches more than moves, never ends), outdoor play (not always possible), nothing.
- **Users and moments:** A child in the living room before dinner; the parent props the phone on a shelf and the child moves away from it.
- **Main jobs (max 3):**
  1. Do today's five animal moves, away from the screen.
  2. Look at the sticker book of animals earned.
  3. Parent corner: space setting, daily limit, delete progress.
- **Money:** Free in version one. Digital content or features must be sold via App Store and Google Play billing; Razorpay/Stripe only for physical goods or real-world services.
- **Not in version one:**
  - Camera or motion-sensor checking of the movement
  - Video of real people
  - Multiplayer or leaderboards
  - Accounts, sync, more than one child

## 2. Platform & stack

| Choice | Pick | Options |
| --- | --- | --- |
| Stack | Flutter | **Flutter** · Expo · Native SwiftUI + Compose |
| Platforms | iOS + Android, phone only | iOS · Android · both; phone or phone + tablet |
| Minimum OS | iOS 17, Android 10 | |
| Backend tier | Local only | **Local only** · Supabase · Own API |
| Accounts | None | None · email magic link · Sign in with Apple + Google |
| Offline | Full | Full · read only · none |

**Services:** None. Moves, animations, music and spoken prompts (on-device text-to-speech) ship inside the app.

**Only you can do:** Apple Developer account (later), Play Console (later). Check each of the 30 moves with a real child for safety before M4.

## 3. Screens

| Screen id | Place | Purpose | Key elements | Extra states |
| --- | --- | --- | --- | --- |
| home | Home | Start today's moves | Animal parade, one big Go button, sticker book button, small parent button | Resting (daily limit reached) |
| safety-note | Sheet, first run and from parent | Tell the parent how to set up | "Clear a space. Prop the phone up. Stay nearby." and an OK button | None |
| move-card | Push from home | Show and time one move | Looping animal animation, spoken prompt ("Hop like a frog!"), big countdown ring (20 s), Start, Skip, 5 progress dots | Ready, moving, finished; paused when app goes to background |
| all-done | Push after 5th move | End the session | New sticker, "Well done" and one Bye button | Sticker book complete |
| stickers | Push from home | See animals earned | Grid of 30 animals, earned ones in colour | Empty |
| parent-gate | Sheet | Keep children out of settings | Hold 3 s, then a sum | Wrong answer |
| parent | Push after gate | Settings | Space (small room / big room or outdoors), sessions per day (1, 2 or 3), music on/off, safety note, delete progress | None |

- **Navigation:** No tabs. home → move-card ×5 → all-done → home.
- **Look:** bouncy, bold, sunny · Brand colour: agent proposes (warm orange family) · Platform feel: one shared design
- **Like:** A PE teacher holding up a picture card. · **Not like:** no video feed, no scores, no "faster!" pressure, no losing.
- **Accessibility:** WCAG 2.2 AA contrast, labels on every control, 44 pt / 48 dp targets (child targets 72 pt or larger), works at the largest text size. The countdown ring is readable from 3 metres; every prompt is spoken.

## 4. Device features & permissions

| Feature | Why | Ask when | If denied |
| --- | --- | --- | --- |
| Keep screen awake (no permission) | Screen must not sleep during a 20 s move | Not asked; on only while move-card is open | Not applicable |
| Audio playback (no permission) | Prompt, music and "finished" cheer the child can hear from across the room | Not asked | If the phone is silent, first move-card shows "Turn the sound up" |

## 5. Flows

### Flow A: First run

1. Opens the app and sees the safety note for the parent. Parent taps OK.
2. Lands on home with a big Go button.
3. Child taps Go and gets the first move.

- Success: Parent has seen the safety note once; child starts moving within 30 seconds of opening.
- Can go wrong: parent skips reading (note is three short lines; it can be reopened in parent corner).

### Flow B: Do today's moves

1. Tap Go. The move-card shows the animal and says the prompt.
2. Child (or parent) taps Start, puts the phone down, and moves until the cheer after 20 seconds.
3. Next move appears, waiting for Start. Skip moves on without a penalty.
4. After five moves: all-done gives one new animal sticker.

- Success: Five moves offered, at least three done, one sticker earned.
- Can go wrong: child cannot do a move (Skip), phone call interrupts (timer pauses and waits for Start), app killed (finished moves kept, no sticker until a session ends).

### Flow C: Settings & account

1. Parent passes the gate.
2. Sets space size and sessions per day, rereads the safety note, deletes progress.

- Success: Next session only uses moves that fit the space.
- Can go wrong: delete tapped by mistake (confirm dialog).

## 6. Requirements

| ID | Requirement (one action) | P | Screen | Flow | Risky | Acceptance lines |
| --- | --- | --- | --- | --- | --- | --- |
| FR-1 | Parent reads the safety note | P0 | safety-note | A | no | [unit] Note shows on the first launch only, until OK is tapped. [widget] Go is not reachable before OK. [shot] Note in light, dark, largest text. |
| FR-2 | Child starts today's moves | P0 | home | B | no | [unit] A session has 5 moves, one from each skill group (balance, jump, crawl, stretch, cross-body) when the space setting allows. [unit] No move repeats from the previous session while others are available. [e2e] Tap Go, first move-card shows. |
| FR-3 | Child does a timed move | P0 | move-card | B | yes | [unit] Timer runs 20 s from Start and then marks the move done. [unit] Timer pauses when the app goes to background and does not finish by itself. [widget] Prompt is spoken once when the card opens and the cheer plays at the end (audio fake). [device] Countdown and cheer are clear from 3 m on a real phone; screen stays awake. |
| FR-4 | Child skips a move | P0 | move-card | B | no | [widget] Skip goes to the next card without the cheer. [unit] A skipped move is saved as skipped, not done. |
| FR-5 | Child earns a sticker | P0 | all-done | B | yes | [unit] A session with 3 or more moves done gives exactly one sticker not owned yet. [unit] A session with fewer than 3 done gives no sticker and a kind "Try again later" message. [e2e] Finish five moves, see a new sticker. |
| FR-6 | Child looks at the sticker book | P0 | stickers | B | yes | [unit] Stickers reload after the store is closed and reopened. [e2e] Kill and relaunch: sticker still there. [shot] Empty, some, all 30. |
| FR-7 | App rests after the daily limit | P1 | home | B | yes | [unit] After the set number of sessions in one local day (default 2), Go is replaced by resting animals. [unit] Go returns on the next local day, including across a daylight-saving change. |
| FR-8 | Parent opens the parent corner | P0 | parent-gate | C | no | [widget] Releasing the hold before 3 s does not open the sum. [unit] A wrong answer shows a new sum; a right answer opens parent. |
| FR-9 | Parent sets the space size | P1 | parent | C | no | [unit] With "small room", sessions never include moves marked big-space (running, long jumps). |
| FR-10 | Parent deletes all progress | P0 | parent | C | yes | [unit] After delete, no stickers or sessions remain and the safety note shows again. [widget] Confirm dialog says "All stickers will be removed. This cannot be undone." |

## 7. Data

| Entity | Fields | Belongs to | Who can read / write |
| --- | --- | --- | --- |
| Move (bundled, read only) | id, animal, prompt, skillGroup, needsBigSpace, animationAsset | app | Everyone on device |
| Session | id, localDate, moves [moveId, done or skipped], finishedAt | device | Device only |
| Sticker | animalId, earnedLocalDate | device | Device only |
| Settings | space, sessionsPerDay, safetyNoteSeen | device | Device only |

- **Sync & conflicts:** N/A: local only
- **Export / import:** None
- **Retention & deletion:** Kept until the parent deletes it or removes the app.

## 8. Promises

- **Privacy:** No data leaves the device. No camera, no microphone, no accounts, no analytics, no ads.
- **Store labels:** Privacy nutrition label and Play Data safety list exactly: no data collected. Apple Kids Category (5 and under), Play Designed for Families.
- **Reliability:** No data lost if the app is killed mid-session.
- **Speed:** First screen usable in < 1 s from cold start on a mid-range Android.
- **Security:** No secrets in the app or repo.
- **Language & region:** English, India.
- **Child safety:** Every move is safe on a hard floor without equipment; no move asks the child to hold the phone; sessions end by themselves.

## 9. Open questions

None. All resolved in section 11.

## 10. Milestones

| Milestone | Goal | Requirements | Demo: done when |
| --- | --- | --- | --- |
| **M0 Setup** | Scaffold, design tokens from DESIGN.md, test helper (in-memory data, fake audio, fake wake lock, fixed clock), one passing test | None | App launches on an Android emulator (iOS simulator deferred: no Mac); tests and lint pass |
| **M1 Core loop** | A session of five timed moves ending in a sticker that is kept | FR-2, FR-3, FR-4, FR-5, FR-6 | Do five moves, earn a sticker, kill the app, reopen: sticker still there |
| **M2 First run & parent corner** | Safety note, gate, delete, all states | FR-1, FR-8, FR-10 | A new parent sees the note, a child finishes a session without help, parent deletes progress |
| **M3 Limits & space** | Daily rest and space setting | FR-7, FR-9 | Small-room setting removes running moves; after two sessions the animals rest |
| **M4 Store ready** | App icon, accessibility pass, privacy labels, Kids Category checks, listing, TestFlight + Play internal track | None | Build is on TestFlight and Play internal testing; final review report has no open P0–P2 |
| **Later** | Not in v1 | Motion-sensor hop counting, tablet, more animals | None |

**Story checks the plan must keep:** every FR in a milestone gets one or more stories; each story names its screen id, its UX block, and one test per acceptance line, written before the code.

## 11. Decisions

Confirmed 2026-12-01. Earlier text in this PRD is updated to match.

| Question | Decision | Source |
| --- | --- | --- |
| iOS on a Windows-only machine | Build shared Flutter code with iOS config; verify on Android emulator; iOS-only checks go to docs/deferred/ until a Mac is available | User |
| Accounts and devices on hand | Real Android phone: yes. Apple Developer: no. Play Console: no. Real iPhone: no | User |
| Animations, music, cheer | Agent draws simple bold vector animals (2–3 frame loops, in code) and synthesizes the music loop and cheer by script; replaceable later | User |
| Stack | Flutter, Riverpod, go_router, local storage only | Accepted default |
| Bundle id prefix com.sixthhat? | Yes: com.sixthhat.hopalong | Accepted default |
| Move length | 20 s for all moves | Accepted default |
| Motion sensor hop counting | No in v1 | Accepted default |
| Move catalogue | 30 moves = 30 different animals, 6 per skill group, at most 2 big-space moves per group so small-room sessions still cover all 5 groups | Accepted default |
| Which sticker is earned | An unowned animal from a move done that session, else any unowned animal; when all 30 are owned, all-done says "Sticker book complete!" and gives no new sticker | Accepted default |
| Resume after background pause | Tapping Start resumes the remaining time | Accepted default |
| What counts toward the daily limit | Only finished sessions (reached all-done); a killed session keeps its done moves but is abandoned | Accepted default |
| Sessions per day choices | 1, 2 (default) or 3 | Accepted default |
| Background music | One cheerful loop, on by default, on/off toggle in parent corner | Accepted default |
| Parent gate sum | Two-number addition answered on a number pad (e.g. 12 + 7) | Accepted default |
| "Turn the sound up" trigger | Shown when media volume is 0 (iOS silent switch cannot be detected) | Accepted default |
| Spoken prompts | On-device TTS, English (India) voice; prompt text shown too | Accepted default |
| Orientation and theme | Portrait only; light and dark mode | Accepted default |
| Brand colour | Warm sunny orange | Accepted default |
| Plan approval (Gate 3), auto mode | Auto-approved 2026-12-02. The user would have been asked to approve: modules core (clock, theme, router, storage, platform, widgets) + features (moves, progress, session, home, stickers, safety, parent); milestones M0 Setup 2, M1 Core loop 5, M2 First run and grown-ups 3, M3 Limits and space 4, M4 Store ready 4 (18 stories); risky S-004, S-006, S-007, S-010, S-011; dropped camera/motion checking, video, scores, accounts, analytics/ads, tablet | Auto (building-app-from-prd-auto) |
| Local store | One JSON file written atomically (ADR 0002), not SQLite: no native database or code generation needed | Auto (Gate 3) |
| Verification split | `sim` on the Android emulator; real-phone checks (3 m readability, sound, wake lock, cold start, TalkBack) and all iOS checks go to docs/deferred/DEVICE.md; store items to docs/deferred/STORE.md | Auto (Gate 3) |
| Backups and the privacy promise | Keep the phone's own system backup (Android Auto Backup, iCloud) on, so a parent who moves to a new phone keeps progress. "No data leaves the device" means the app never sends anything; the privacy text and store answers say the phone's own backup may include the file (M4 R3). No `allowBackup="false"` | Auto (M4 review R3) |
| Parent-facing save-error words | A failed or refused Grown-ups settings save shows "Couldn't save. Please try again."; a failed or refused delete shows "Couldn't delete. Please try again." Both as a short SnackBar on the Grown-ups screen only; children never see them (M3 R3) | User approved (added after review) |

## Glossary (optional)

| Term | Means |
| --- | --- |
| Move | One animal movement done for 20 seconds |
| Skill group | Balance, jump, crawl, stretch or cross-body |
| Session | Five moves ending on all-done |
