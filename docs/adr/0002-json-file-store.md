# 0002 One JSON file, written atomically, is the store

Status: accepted, 2026-12-02
Context: The data is tiny (settings, a few hundred sessions at most, 30 stickers), local only, and must survive the app being killed. A SQL database adds native libraries and code generation that are fragile to build and test on Windows.
Decision: A single `hop_along.json` document (version 1) behind a `DocStore` interface. Writes go through one queue: write `.tmp`, flush, rename. Tests use `MemoryStore`. A corrupt file is renamed aside and an empty doc is used.
Consequences: No migrations framework; the `version` field drives a hand-written upgrade if the shape changes. Whole-file writes are fine at this size; revisit if sessions grow past ~5,000 or multiple children arrive.
