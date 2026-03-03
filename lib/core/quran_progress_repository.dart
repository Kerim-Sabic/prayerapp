import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'companion_models.dart';

abstract class ProgressRepository {
  Future<QuranChallengeState> loadQuranChallenge({required int dailyGoal});
  Future<void> saveQuranChallenge(QuranChallengeState state);
  Future<TasbihState> loadTasbihState();
  Future<void> saveTasbihState(TasbihState state);
  Future<FastingState> loadFastingState();
  Future<void> saveFastingState(FastingState state);
}

class SharedPreferencesProgressRepository implements ProgressRepository {
  SharedPreferencesProgressRepository(this._preferences);

  static const String _quranChallengeKey = 'manarah.progress.quran.v2';
  static const String _tasbihKey = 'manarah.progress.tasbih.v1';
  static const String _fastingKey = 'manarah.progress.fasting.v1';

  final SharedPreferences _preferences;

  @override
  Future<QuranChallengeState> loadQuranChallenge({required int dailyGoal}) async {
    final payload = _readMap(_quranChallengeKey);
    if (payload == null) {
      return QuranChallengeState.initial(goal: dailyGoal);
    }
    final state = QuranChallengeState.fromMap(payload);
    return state.copyWith(dailyGoal: dailyGoal);
  }

  @override
  Future<void> saveQuranChallenge(QuranChallengeState state) async {
    await _writeMap(
      _quranChallengeKey,
      <String, Object>{
        'version': 2,
        'data': state.toMap(),
      },
    );
  }

  @override
  Future<TasbihState> loadTasbihState() async {
    final payload = _readMap(_tasbihKey);
    if (payload == null) {
      return TasbihState.initial;
    }
    return TasbihState.fromMap(payload);
  }

  @override
  Future<void> saveTasbihState(TasbihState state) async {
    await _writeMap(
      _tasbihKey,
      <String, Object>{
        'version': 1,
        'data': state.toMap(),
      },
    );
  }

  @override
  Future<FastingState> loadFastingState() async {
    final payload = _readMap(_fastingKey);
    if (payload == null) {
      return FastingState.initial;
    }
    return FastingState.fromMap(payload);
  }

  @override
  Future<void> saveFastingState(FastingState state) async {
    await _writeMap(
      _fastingKey,
      <String, Object>{
        'version': 1,
        'data': state.toMap(),
      },
    );
  }

  Map<String, Object?>? _readMap(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return null;
    }
    final wrapper = Map<String, Object?>.from(decoded);
    final data = wrapper['data'];
    if (data is Map<String, Object?>) {
      return data;
    }
    if (data is Map) {
      return Map<String, Object?>.from(data);
    }
    return null;
  }

  Future<void> _writeMap(String key, Map<String, Object> map) async {
    await _preferences.setString(key, jsonEncode(map));
  }
}
