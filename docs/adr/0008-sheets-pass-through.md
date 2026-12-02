# 0008 core/router/sheets.dart opens one feature's sheet for another

Status: accepted, 2026-12-02
Context: Home must open the safety note (features/safety/ui) and the grown-ups gate (features/parent/ui), and Grown-ups must open the safety note. ARCHITECTURE forbids a feature importing another feature's `ui`. `core/router` already imports every screen to build the routes.
Decision: `lib/core/router/sheets.dart` is the single, named exception. It holds one pass-through function per sheet that another feature may open (today `openSafetyNote`, `openParentGate`). A feature reaches another feature's sheet only through it. The pass-through takes a `BuildContext` and plain values and returns a plain result, never a widget or a provider. Any new entry needs a line here.
Consequences: The direction stays feature -> core/router -> feature ui, which `test/architecture_test.dart` does not flag because the feature files import only `core`. A sheet that needs more than a call and a result is a sign to move it to `core/widgets` instead.
