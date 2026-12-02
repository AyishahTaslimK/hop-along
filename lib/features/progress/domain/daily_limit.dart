import 'progress_doc.dart';

/// The daily limit: after [Settings.sessionsPerDay] finished sessions on one
/// local day, the animals rest until the next local day. Pure: today's date
/// (`yyyy-MM-dd`) comes in from the injected clock.
abstract final class DailyLimit {
  /// Sessions that were finished (not stopped) and started on [today].
  static int finishedOn(ProgressDoc doc, String today) => doc.sessions
      .where((s) => s.localDate == today && s.finishedAt != null)
      .length;

  static bool isResting(ProgressDoc doc, String today) =>
      finishedOn(doc, today) >= doc.settings.sessionsPerDay;
}
