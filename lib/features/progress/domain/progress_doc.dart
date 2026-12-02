enum Space { small, big }

enum MoveResult { done, skipped }

class Settings {
  const Settings({
    this.space = Space.big,
    this.sessionsPerDay = 2,
    this.musicOn = true,
    this.safetyNoteSeen = false,
  });

  final Space space;
  final int sessionsPerDay;
  final bool musicOn;
  final bool safetyNoteSeen;

  Settings copyWith({
    Space? space,
    int? sessionsPerDay,
    bool? musicOn,
    bool? safetyNoteSeen,
  }) => Settings(
    space: space ?? this.space,
    sessionsPerDay: sessionsPerDay ?? this.sessionsPerDay,
    musicOn: musicOn ?? this.musicOn,
    safetyNoteSeen: safetyNoteSeen ?? this.safetyNoteSeen,
  );

  Map<String, dynamic> toJson() => {
    'space': space.name,
    'sessionsPerDay': sessionsPerDay,
    'musicOn': musicOn,
    'safetyNoteSeen': safetyNoteSeen,
  };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
    space: Space.values.byName(j['space'] as String),
    sessionsPerDay: j['sessionsPerDay'] as int,
    musicOn: j['musicOn'] as bool,
    safetyNoteSeen: j['safetyNoteSeen'] as bool,
  );
}

class SessionMove {
  const SessionMove(this.moveId, [this.result]);

  final String moveId;
  final MoveResult? result;

  Map<String, dynamic> toJson() => {'moveId': moveId, 'result': result?.name};

  factory SessionMove.fromJson(Map<String, dynamic> j) => SessionMove(
    j['moveId'] as String,
    j['result'] == null
        ? null
        : MoveResult.values.byName(j['result'] as String),
  );
}

class Session {
  const Session({
    required this.id,
    required this.localDate,
    required this.moves,
    this.finishedAt,
  });

  final String id;
  final String localDate;
  final List<SessionMove> moves;
  final String? finishedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'localDate': localDate,
    'moves': [for (final m in moves) m.toJson()],
    'finishedAt': finishedAt,
  };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
    id: j['id'] as String,
    localDate: j['localDate'] as String,
    moves: [
      for (final m in j['moves'] as List)
        SessionMove.fromJson(m as Map<String, dynamic>),
    ],
    finishedAt: j['finishedAt'] as String?,
  );
}

class Sticker {
  const Sticker(this.animalId, this.earnedLocalDate);

  final String animalId;
  final String earnedLocalDate;

  Map<String, dynamic> toJson() => {
    'animalId': animalId,
    'earnedLocalDate': earnedLocalDate,
  };

  factory Sticker.fromJson(Map<String, dynamic> j) =>
      Sticker(j['animalId'] as String, j['earnedLocalDate'] as String);
}

class ProgressDoc {
  const ProgressDoc({
    this.settings = const Settings(),
    this.sessions = const [],
    this.stickers = const [],
  });

  static const version = 1;

  final Settings settings;
  final List<Session> sessions;
  final List<Sticker> stickers;

  Map<String, dynamic> toJson() => {
    'version': version,
    'settings': settings.toJson(),
    'sessions': [for (final s in sessions) s.toJson()],
    'stickers': [for (final s in stickers) s.toJson()],
  };

  factory ProgressDoc.fromJson(Map<String, dynamic> j) => ProgressDoc(
    settings: Settings.fromJson(j['settings'] as Map<String, dynamic>),
    sessions: [
      for (final s in j['sessions'] as List)
        Session.fromJson(s as Map<String, dynamic>),
    ],
    stickers: [
      for (final s in j['stickers'] as List)
        Sticker.fromJson(s as Map<String, dynamic>),
    ],
  );
}
