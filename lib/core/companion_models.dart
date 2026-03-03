import 'package:collection/collection.dart';

enum KhatmaProgressStatus { inactive, ahead, onTrack, behind }

class ReadingProgressEntry {
  const ReadingProgressEntry({
    required this.day,
    required this.pages,
    required this.lastReadPage,
  });

  final DateTime day;
  final List<int> pages;
  final int lastReadPage;

  int get pagesReadCount => pages.length;

  bool completedGoal(int goal) => pagesReadCount >= goal;

  ReadingProgressEntry copyWith({
    DateTime? day,
    List<int>? pages,
    int? lastReadPage,
  }) {
    return ReadingProgressEntry(
      day: day ?? this.day,
      pages: pages ?? this.pages,
      lastReadPage: lastReadPage ?? this.lastReadPage,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'day': day.toIso8601String(),
      'pages': pages,
      'lastReadPage': lastReadPage,
    };
  }

  factory ReadingProgressEntry.fromMap(Map<String, Object?> map) {
    final rawPages = map['pages'] as List<Object?>? ?? const <Object?>[];
    return ReadingProgressEntry(
      day: DateTime.tryParse(map['day'] as String? ?? '') ?? DateTime.now(),
      pages: rawPages.whereType<num>().map((page) => page.toInt()).toList()..sort(),
      lastReadPage: map['lastReadPage'] as int? ?? 1,
    );
  }
}

class KhatmaPlan {
  const KhatmaPlan({
    required this.targetDate,
    required this.startDate,
    required this.startPage,
  });

  final DateTime? targetDate;
  final DateTime? startDate;
  final int startPage;

  static const KhatmaPlan empty = KhatmaPlan(
    targetDate: null,
    startDate: null,
    startPage: 1,
  );

  bool get isActive => targetDate != null && startDate != null;

  int pagesPerDayFor(int currentPage, DateTime now) {
    if (!isActive || targetDate == null) {
      return 0;
    }
    final remainingPages = (605 - currentPage).clamp(0, 604);
    final remainingDays = targetDate!
            .difference(DateTime(now.year, now.month, now.day))
            .inDays
            .clamp(0, 3650) +
        1;
    if (remainingPages == 0) {
      return 0;
    }
    return (remainingPages / remainingDays).ceil();
  }

  double expectedProgressFor(DateTime now) {
    if (!isActive || targetDate == null || startDate == null) {
      return 0;
    }
    final totalDays = targetDate!.difference(startDate!).inDays + 1;
    if (totalDays <= 0) {
      return 1;
    }
    final elapsedDays = now.difference(startDate!).inDays.clamp(0, totalDays);
    return (elapsedDays / totalDays).clamp(0, 1);
  }

  KhatmaProgressStatus statusFor({
    required int currentPage,
    required DateTime now,
  }) {
    if (!isActive) {
      return KhatmaProgressStatus.inactive;
    }
    final expectedPage = startPage + ((604 - startPage + 1) * expectedProgressFor(now)).round();
    final delta = currentPage - expectedPage;
    if (delta >= 8) {
      return KhatmaProgressStatus.ahead;
    }
    if (delta <= -8) {
      return KhatmaProgressStatus.behind;
    }
    return KhatmaProgressStatus.onTrack;
  }

  KhatmaPlan copyWith({
    DateTime? targetDate,
    DateTime? startDate,
    int? startPage,
    bool clearTargetDate = false,
    bool clearStartDate = false,
  }) {
    return KhatmaPlan(
      targetDate: clearTargetDate ? null : targetDate ?? this.targetDate,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      startPage: startPage ?? this.startPage,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'targetDate': targetDate?.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'startPage': startPage,
    };
  }

  factory KhatmaPlan.fromMap(Map<String, Object?> map) {
    return KhatmaPlan(
      targetDate: DateTime.tryParse(map['targetDate'] as String? ?? ''),
      startDate: DateTime.tryParse(map['startDate'] as String? ?? ''),
      startPage: (map['startPage'] as int? ?? 1).clamp(1, 604),
    );
  }
}

class QuranChallengeState {
  const QuranChallengeState({
    required this.dailyGoal,
    required this.history,
    required this.lastReadPage,
    required this.streakCount,
    required this.bestStreak,
    required this.pagesCompletedToday,
    required this.khatmaPlan,
  });

  final int dailyGoal;
  final List<ReadingProgressEntry> history;
  final int lastReadPage;
  final int streakCount;
  final int bestStreak;
  final int pagesCompletedToday;
  final KhatmaPlan khatmaPlan;

  static QuranChallengeState initial({int goal = 2}) {
    return QuranChallengeState(
      dailyGoal: goal,
      history: const <ReadingProgressEntry>[],
      lastReadPage: 1,
      streakCount: 0,
      bestStreak: 0,
      pagesCompletedToday: 0,
      khatmaPlan: KhatmaPlan.empty,
    );
  }

  double get goalProgress => dailyGoal == 0 ? 0 : (pagesCompletedToday / dailyGoal).clamp(0, 1);

  int get totalLoggedPages => history.fold<int>(0, (sum, item) => sum + item.pagesReadCount);

  ReadingProgressEntry? entryFor(DateTime day) {
    return history.firstWhereOrNull(
      (entry) =>
          entry.day.year == day.year &&
          entry.day.month == day.month &&
          entry.day.day == day.day,
    );
  }

  QuranChallengeState copyWith({
    int? dailyGoal,
    List<ReadingProgressEntry>? history,
    int? lastReadPage,
    int? streakCount,
    int? bestStreak,
    int? pagesCompletedToday,
    KhatmaPlan? khatmaPlan,
  }) {
    return QuranChallengeState(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      history: history ?? this.history,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      streakCount: streakCount ?? this.streakCount,
      bestStreak: bestStreak ?? this.bestStreak,
      pagesCompletedToday: pagesCompletedToday ?? this.pagesCompletedToday,
      khatmaPlan: khatmaPlan ?? this.khatmaPlan,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'dailyGoal': dailyGoal,
      'history': history.map((entry) => entry.toMap()).toList(),
      'lastReadPage': lastReadPage,
      'streakCount': streakCount,
      'bestStreak': bestStreak,
      'pagesCompletedToday': pagesCompletedToday,
      'khatmaPlan': khatmaPlan.toMap(),
    };
  }

  factory QuranChallengeState.fromMap(Map<String, Object?> map) {
    final rawHistory = map['history'] as List<Object?>? ?? const <Object?>[];
    final rawPlan = map['khatmaPlan'];
    return QuranChallengeState(
      dailyGoal: (map['dailyGoal'] as int? ?? 2).clamp(1, 20),
      history: rawHistory.map((item) {
        if (item is Map<String, Object?>) {
          return ReadingProgressEntry.fromMap(item);
        }
        return ReadingProgressEntry.fromMap(Map<String, Object?>.from(item as Map));
      }).toList()
        ..sort((a, b) => a.day.compareTo(b.day)),
      lastReadPage: (map['lastReadPage'] as int? ?? 1).clamp(1, 604),
      streakCount: map['streakCount'] as int? ?? 0,
      bestStreak: map['bestStreak'] as int? ?? 0,
      pagesCompletedToday: map['pagesCompletedToday'] as int? ?? 0,
      khatmaPlan: rawPlan is Map<String, Object?>
          ? KhatmaPlan.fromMap(rawPlan)
          : rawPlan is Map
              ? KhatmaPlan.fromMap(Map<String, Object?>.from(rawPlan))
              : KhatmaPlan.empty,
    );
  }
}

class TasbihSession {
  const TasbihSession({
    required this.phrase,
    required this.count,
    required this.completedAt,
  });

  final String phrase;
  final int count;
  final DateTime completedAt;

  Map<String, Object> toMap() {
    return <String, Object>{
      'phrase': phrase,
      'count': count,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory TasbihSession.fromMap(Map<String, Object?> map) {
    return TasbihSession(
      phrase: map['phrase'] as String? ?? '',
      count: map['count'] as int? ?? 0,
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class TasbihState {
  const TasbihState({
    required this.selectedPhrase,
    required this.currentCount,
    required this.recentSessions,
  });

  final String selectedPhrase;
  final int currentCount;
  final List<TasbihSession> recentSessions;

  static const TasbihState initial = TasbihState(
    selectedPhrase: 'SubhanAllah',
    currentCount: 0,
    recentSessions: <TasbihSession>[],
  );

  TasbihState copyWith({
    String? selectedPhrase,
    int? currentCount,
    List<TasbihSession>? recentSessions,
  }) {
    return TasbihState(
      selectedPhrase: selectedPhrase ?? this.selectedPhrase,
      currentCount: currentCount ?? this.currentCount,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'selectedPhrase': selectedPhrase,
      'currentCount': currentCount,
      'recentSessions': recentSessions.map((session) => session.toMap()).toList(),
    };
  }

  factory TasbihState.fromMap(Map<String, Object?> map) {
    final rawSessions = map['recentSessions'] as List<Object?>? ?? const <Object?>[];
    return TasbihState(
      selectedPhrase: map['selectedPhrase'] as String? ?? initial.selectedPhrase,
      currentCount: map['currentCount'] as int? ?? initial.currentCount,
      recentSessions: rawSessions.map((item) {
        if (item is Map<String, Object?>) {
          return TasbihSession.fromMap(item);
        }
        return TasbihSession.fromMap(Map<String, Object?>.from(item as Map));
      }).toList(),
    );
  }
}

class FastLogEntry {
  const FastLogEntry({
    required this.date,
    required this.label,
    required this.completed,
  });

  final DateTime date;
  final String label;
  final bool completed;

  FastLogEntry copyWith({
    DateTime? date,
    String? label,
    bool? completed,
  }) {
    return FastLogEntry(
      date: date ?? this.date,
      label: label ?? this.label,
      completed: completed ?? this.completed,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'date': date.toIso8601String(),
      'label': label,
      'completed': completed,
    };
  }

  factory FastLogEntry.fromMap(Map<String, Object?> map) {
    return FastLogEntry(
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      label: map['label'] as String? ?? '',
      completed: map['completed'] as bool? ?? false,
    );
  }
}

class FastingState {
  const FastingState({
    required this.logs,
  });

  final List<FastLogEntry> logs;

  static const FastingState initial = FastingState(logs: <FastLogEntry>[]);

  FastingState copyWith({
    List<FastLogEntry>? logs,
  }) {
    return FastingState(
      logs: logs ?? this.logs,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'logs': logs.map((entry) => entry.toMap()).toList(),
    };
  }

  factory FastingState.fromMap(Map<String, Object?> map) {
    final rawLogs = map['logs'] as List<Object?>? ?? const <Object?>[];
    return FastingState(
      logs: rawLogs.map((item) {
        if (item is Map<String, Object?>) {
          return FastLogEntry.fromMap(item);
        }
        return FastLogEntry.fromMap(Map<String, Object?>.from(item as Map));
      }).toList(),
    );
  }
}
