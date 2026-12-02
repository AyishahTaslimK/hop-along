# 0007 cupertino_ui for native iOS dialog actions

Status: accepted, 2026-12-02
Context: Flutter moved Material and Cupertino out of the framework; `package:flutter/cupertino.dart` is deprecated. The iOS stop alert needs `CupertinoDialogAction` (R21). `cupertino_ui` is already in the lockfile as a dependency of `material_ui`.
Decision: Add `cupertino_ui` as a direct dependency, the same first-party Flutter package family as `material_ui`. It has no network code. Use it only for iOS-style widgets.
Consequences: No new transitive packages. The rule "no new package without an ADR" is met by this record.
