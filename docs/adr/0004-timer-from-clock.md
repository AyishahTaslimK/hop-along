# 0004 Timer counts clock time, not ticks

Status: accepted, 2026-12-02
Context: A 20 s move must end at 20 s even if frames drop, and must pause when the app is backgrounded and never finish by itself.
Decision: `MoveTimer` is a pure state machine fed `now` from the injected Clock; remaining = remainingAtStart - (now - startedAt). A Ticker only triggers redraws. AppLifecycleListener pauses on hidden/paused.
Consequences: Fully unit-testable with FakeClock and FakeTicker. The ring redraws at 10 Hz; smoother motion can come from an implicit animation over the same value.
