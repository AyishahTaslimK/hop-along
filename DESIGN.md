# Hop Along design

Feel: bouncy, bold, sunny. Reference: a PE teacher holding up a big
picture card. Platform stance: one brand design (Flutter), adapted per
platform where people feel it: back gesture and top-left back, sheet
shape and drag handle, alerts (`showAdaptiveDialog`), switches
(`Switch.adaptive`), scroll physics, status bar. Portrait only. No tabs.

## Color roles

Contrast is measured (WCAG 2.x). Body text needs 4.5:1, large text and
shapes 3:1.

| Role | Light | Dark | Used for | Contrast |
| --- | --- | --- | --- | --- |
| background | #FFF8EC | #1C130C | screens (warm cream / cocoa) | — |
| surface | #FFFFFF | #2A1D13 | sheets, grouped rows, sticker cells | — |
| surfaceSunk | #FFEFD6 | #24180F | sun disc behind the animal, number pad keys | — |
| text | #2B1A0E | #FFF3E6 | all body and titles | 15.8 / 16.7 |
| textSecondary | #6B4E37 | #D9C2AA | helpers, captions, counts | 7.2 / 10.7 |
| accent | #FF8A1F | #FF9A3D | child button fill (Go, Start, Skip, Bye), selection | fill only |
| onAccent | #2B1A0E | #1C130C | text and icons on accent | 7.1 / 8.7 |
| accentEdge | #B54708 | #FFB066 | 3 pt border under/around accent buttons so the shape reads | 5.1 / 10.2 on bg |
| accentText | #B54708 | #FFB066 | orange text and links (Grown-ups, Read the safety note) | 5.1 / 10.2 |
| ringFill | #D9480F | #FF9A3D | countdown ring remaining arc, hold-button fill | 3.5 / 5.6 on track |
| ringTrack | #FFE2C2 | #4A3322 | countdown ring empty arc | — |
| sun | #FFC93C | #FFD25E | finished ring burst, "Well done", earned-sticker glow | onAccent 10.9 / 12.8 |
| success | #2E7D32 | #7BD88F | done tick in progress dots | 4.9 / 10.5 |
| destructive | #C62828 | #FF8A80 | Delete all progress, Stop in alert | 5.3 / 8.0 |
| silhouette | #D6C0A6 | #5E4A38 | unearned sticker shapes (always with "?" glyph) | — |

Animal art: full-body, flat vector characters with a 2.6 pt #2B1A0E
outline, big eyes with a highlight, pink cheeks, a lighter belly, and a
soft ground shadow. Each has its own fixed palette and is drawn on the
surfaceSunk sun disc so it reads in both modes. Source of truth:
`tools/animal-art.js`; `node tools/build-art.js` writes
`assets/animals/<id>_1.svg`, `<id>_2.svg` and `<id>_sleep.svg` (static
colours, for flutter_svg) and refreshes the prototype. Never hand-edit the
SVGs.

## Type

Font: the system font (SF Pro on iOS, Roboto on Android). No bundled or
downloaded font in v1: nothing is fetched at runtime. Heavy weights carry
the playful feel. Sizes scale with the OS text size (TextScaler); the
countdown digits clamp at 1.0–1.3× so they never clip the ring.

| Style | Size / weight | Used for |
| --- | --- | --- |
| display | 96 / 900, tabular figures | countdown seconds |
| largeTitle | 40 / 800 | "Hop Along", "Well done", Go label |
| title | 28 / 800 | prompts on move-card, screen titles |
| headline | 22 / 700 | child button labels, sheet titles |
| body | 18 / 600 | safety lines, messages |
| callout | 16 / 600 | parent rows, helpers |
| caption | 14 / 600 | sticker names, footers |

Two weights on a screen at most (one heavy, one 600).

## Space and shape

Space (4 pt grid): 4, 8, 12, 16, 24, 32, 48. Screen margin 20.
Radius: 12 (grown-up controls, banners), 24 (sticker cells, cards),
28 (sheets, top corners), full (child buttons are circles or pills).
Elevation: none. Depth comes from the 3 pt accentEdge "lip" under child
buttons, which drops to 0 when pressed (the button sinks).

## Motion

Bouncy, never frantic. Presses scale to 0.94 in 90 ms and spring back
(easeOutBack, 250 ms). Screens push with platform transitions. Sticker pop:
scale 0 → 1.15 → 1 over 450 ms with a half turn. Animal loops: 2 frames
at 4 frames per second, a gentle bob. Countdown ring moves smoothly
(not ticking). Reduce Motion: animals hold frame 1, pops become 200 ms
fades, presses no longer scale, the ring still empties.

## Components

| Component | Spec |
| --- | --- |
| GoButton | 168 pt circle with a 14 pt ringTrack halo, accent fill, accentEdge lip, "Go" largeTitle onAccent |
| ChildButton | pill, min height 72, accent fill + lip; secondary variant is surface fill with accentEdge border (Skip) |
| CountdownRing | 72% of screen width, 20 pt stroke, ringFill over ringTrack; centre holds Start (96 pt circle) or the seconds in display |
| ProgressDots | 5 dots 16 pt; done = success fill + tick, skipped = hollow + dash, current = 24 pt accent ring |
| AnimalView | full-body animal SVG on a surfaceSunk circle; frames _1 and _2 swap every 450 ms acting out the move (hop, one-leg wobble, trunk swing, ...); _sleep for resting (eyes closed, "z"); silhouette = the same art tinted silhouette (ColorFilter srcIn) with a "?" |
| StickerCell | surface card r24, 100 pt+, animal in colour + caption name; unearned = silhouette + "?" |
| SoundBanner | surface, r12, speaker icon, body text, top of move-card |
| GrownUpsButton | text button, accentText, 48 dp target, top-right |
| HoldButton | 88 pt circle with ring that fills over 3 s |
| NumberPad | 3×4 keys 64 pt, surfaceSunk, r12 |
| SettingsGroup | grouped rows on surface, r12; segmented choice, Switch.adaptive, destructive row |
| Sheet | surface, r28 top, drag handle when dismissible |
| Alert | platform-adaptive dialog; destructive button named for its action |

## Refused

- Gradients on buttons and cards; purple-to-blue anything.
- Every element in its own shadowed card: only sticker cells and sheets are cards.
- Emoji as icons: all icons and animals are drawn vectors.
- Scores, stars, streaks, timers that say "faster", leaderboards, red "fail" states.
- Video, photos of people, camera views.
- Onboarding carousels: one three-line safety note, then Go.
- Ads, paywalls, purchase prompts.
- Tiny tap targets for the child: nothing a child taps is under 72 pt.
- Centered text everywhere: parent screens are left-aligned; only the child's single-focus screens centre.
