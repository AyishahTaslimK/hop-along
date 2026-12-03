# Hop Along

Built from docs/PRD.md with the SBMA PRD workflow (auto mode). Stack:
Flutter (Riverpod, go_router), local storage only, iOS + Android phone.
This machine is Windows: Android emulator only; iOS checks go to
docs/deferred/.

## Every session
- Read `docs/STATE.md` first, then only the files it lists.
- One thing at a time: no subagents, except the builder and reviewer
  subagents that the `building-app-from-prd-auto` orchestrator starts.
  An agent starts none. Nothing in parallel, one tool call per message,
  one build or simulator at a time. Only one session works on this
  project at once.
- Read docs by section (headings, line ranges), not whole. Read the PRD
  only for its Decisions table. Never open `prototype/index.html` to
  build; the story's UX block and `DESIGN.md` hold what code needs. Open
  one screen with `grep -n 'data-screen="<id>"'` only when a detail is
  missing.
- Look up APIs in current docs (Dart and Flutter MCP, Context7), not
  package sources.
- While a story is in progress, run only its tests. Run the full suite
  before each commit. Show only failures and the summary line.
- Commit at each finished story. Update `docs/STATE.md` in the same
  commit.
- If the session has been compacted or context runs low: an agent
  finishes the current story, updates `docs/STATE.md`, commits, and
  reports it; the orchestrator starts a fresh agent to continue.
- Push `main` to `origin` (github.com/AyishahTaslimK/hop-along) only
  when the user asks. Never force-push.

## Project rules
- Read docs/ARCHITECTURE.md before adding a module or a dependency. A
  change to its rules needs a new ADR.
- No raw colors, font sizes, or spacing numbers outside `lib/core/theme/`.
  Animal art may use its own fixed palette inside its art folder.
- Words on screen come from `docs/UX.md` exactly; terms from
  `docs/GLOSSARY.md`. Moves come from `docs/MOVES.md`.
- No network, analytics, ads, accounts, camera, or microphone. No package
  that phones home. Fonts and sounds are bundled, never downloaded at
  runtime.
- Time and "local day" come from the injected clock, never `DateTime.now()`
  in feature code.

## Packages (M0)
Chosen: flutter_riverpod, go_router, flutter_svg, path_provider, flutter_tts,
audioplayers, wakelock_plus, flutter_volume_controller, material_ui (Flutter
now deprecates `package:flutter/material.dart`; import `material_ui`),
date_logic (path `../shared/packages/date_logic`), cupertino_ui (ADR 0007, iOS stop alert). Rejected: drift,
shared_preferences, mocktail, any backend SDK. No new package without an ADR.
