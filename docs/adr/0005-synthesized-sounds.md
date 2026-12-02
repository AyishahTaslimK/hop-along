# 0005 Sounds are synthesized at build time

Status: accepted, 2026-12-02
Context: The PRD wants one cheerful music loop and a cheer; the user asked the agent to make them; nothing may be downloaded at runtime and no third-party licence is wanted.
Decision: `tools/build-sounds.js` (Node, no dependencies) synthesizes `assets/sounds/music_loop.wav` (8 bars, seamless loop, quiet) and `cheer.wav` (rising arpeggio + sparkle) into 16-bit mono WAV. Played with audioplayers.
Consequences: Fully owned audio, small files. Quality is simple; the user can swap files later (docs/deferred/MANUAL.md) without code changes.
