# Device checks

Work that needs a real phone or a Mac.

| ID | Story | What to do | Exact steps | Why deferred | Status |
| --- | --- | --- | --- | --- | --- |
| DEV-1 | S-001, S-002 | Launch on iOS simulator, light and dark | 1. On a Mac with Xcode: `flutter run -d "iPhone 16"`. 2. Toggle appearance in Settings > Developer > Dark Appearance. 3. Check home and Design gallery (all 30 animals) in both modes. | No Mac on this machine (ADR 0006) | open |
| DEV-2 | S-004 | Check the move-card on a real Android phone: countdown readable from 3 m, cheer volume, screen stays awake | 1. Install the debug build on the phone, propped up. 2. Tap Go, then Start. 3. Stand 3 m away: can you read the seconds and ring? 4. Let the 20 s run without touching the phone: the screen must not dim or lock. 5. At the end: is the cheer clearly heard but not loud? Is the music quiet enough to hear the spoken prompt? 6. Press Home during a move: it must show Paused when you return. | Needs a real phone and a person | open |
| DEV-3 | S-004 | Same move-card check on an iPhone | Repeat DEV-2 on an iPhone (iOS 17+): also check the spoken prompt voice (en-IN) and that silent mode does not hide the cheer. | No Mac or iPhone here (ADR 0006) | open |
