import 'dart:async';
import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'app_data.dart';
import 'app_types.dart';
import 'companion_models.dart';
import 'location_resolver.dart';
import 'prayer_reminder_scheduler.dart';
import 'quran_playback_state.dart';
import 'quran_progress_repository.dart';
import 'timezone_resolver.dart';

class AppController extends ChangeNotifier implements QuranPlaybackCoordinator {
  AppController({
    AudioPlayer? audioPlayer,
    FlutterLocalNotificationsPlugin? notifications,
    LocationResolver? locationResolver,
    PrayerReminderScheduler? reminderScheduler,
    TimezoneResolver? timezoneResolver,
  })  : _audioPlayer = audioPlayer ?? AudioPlayer(),
        _notifications = notifications ?? FlutterLocalNotificationsPlugin(),
        _locationResolver = locationResolver,
        _reminderScheduler = reminderScheduler,
        _timezoneResolver = timezoneResolver ?? createTimezoneResolver();

  static const String _settingsKey = 'manarah.settings.v2';
  static const List<String> tasbihPhrases = <String>[
    'SubhanAllah',
    'Alhamdulillah',
    'Allahu Akbar',
    'La ilaha illa Allah',
    'Astaghfirullah',
    'Allahumma salli ala Muhammad',
  ];

  final AudioPlayer _audioPlayer;
  final FlutterLocalNotificationsPlugin _notifications;
  final LocationResolver? _locationResolver;
  final PrayerReminderScheduler? _reminderScheduler;
  final TimezoneResolver _timezoneResolver;

  SharedPreferences? _preferences;
  ProgressRepository? _progressRepository;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<int?>? _playerIndexSubscription;
  Timer? _ticker;

  AppSettings _settings = const AppSettings.defaults();
  LocationSnapshot? _resolvedLocation;
  List<PrayerDayPlan> _plans = const <PrayerDayPlan>[];
  List<QuranSearchResult> _searchResults = const <QuranSearchResult>[];
  QuranChallengeState _quranChallenge = QuranChallengeState.initial();
  TasbihState _tasbihState = TasbihState.initial;
  FastingState _fastingState = FastingState.initial;
  QuranPlaybackState _playbackState = QuranPlaybackState.idle;
  ReminderPermissionSnapshot _notificationPermissions = const ReminderPermissionSnapshot(
    supported: false,
    notificationsGranted: false,
    exactAlarmsGranted: false,
    detail: 'Notification permissions have not been checked yet.',
  );
  PlatformReadiness _platformReadiness = const PlatformReadiness.defaults();

  bool _isBootstrapping = true;
  bool _isRefreshing = false;
  bool _isSearching = false;

  String _deviceTimeZoneId = 'UTC';
  String? _statusMessage;
  String _searchQuery = '';
  StartupStage _startupStage = StartupStage.prayerSchedule;

  int _selectedSurah = 1;
  int _selectedPage = 1;
  int? _highlightedVerse;
  QuranViewMode _selectedQuranView = const AppSettings.defaults().defaultQuranView;
  CompanionSection _selectedCompanionSection = const AppSettings.defaults().companionLastTab;

  List<QuranPlaybackItem> _playbackQueue = const <QuranPlaybackItem>[];

  bool get isBootstrapping => _isBootstrapping;
  bool get isRefreshing => _isRefreshing;
  bool get isSearching => _isSearching;
  bool get notificationsSupported => reminderScheduler.supported;
  String? get statusMessage => _statusMessage;
  String? get bootstrapStageLabel => _isBootstrapping ? _startupStage.label : null;
  StartupStage get startupStage => _startupStage;
  String get deviceTimeZoneId => _deviceTimeZoneId;
  AppSettings get settings => _settings;
  LocationSnapshot? get resolvedLocation => _resolvedLocation;
  List<PrayerDayPlan> get plans => _plans;
  List<QuranSearchResult> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  int get selectedSurah => _selectedSurah;
  int get selectedPage => _selectedPage;
  int? get highlightedVerse => _highlightedVerse;
  QuranChallengeState get quranChallenge => _quranChallenge;
  TasbihState get tasbihState => _tasbihState;
  FastingState get fastingState => _fastingState;
  @override
  QuranPlaybackState get playbackState => _playbackState;
  QuranViewMode get selectedQuranView => _selectedQuranView;
  CompanionSection get selectedCompanionSection => _selectedCompanionSection;
  ReminderPermissionSnapshot get notificationPermissions => _notificationPermissions;
  PlatformReadiness get platformReadiness => _platformReadiness;
  PrayerReminderScheduler get reminderScheduler =>
      _reminderScheduler ?? LocalPrayerReminderScheduler(_notifications);
  LocationResolver get locationResolver => _locationResolver ?? GeolocatorLocationResolver();

  PrayerDayPlan? get todayPlan {
    if (_plans.isEmpty) {
      return null;
    }
    final now = currentLocalDateTime;
    return _plans.firstWhereOrNull((plan) => _sameDate(plan.localDate, now));
  }

  PrayerSnapshot? get prayerSnapshot {
    if (_plans.isEmpty) {
      return null;
    }

    final now = currentLocalDateTime;
    final ordered = _plans.expand((plan) => plan.obligatoryPrayers).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    if (ordered.isEmpty) {
      return null;
    }

    final current = ordered.lastWhereOrNull((entry) => !entry.time.isAfter(now)) ?? ordered.first;
    final next = ordered.firstWhereOrNull((entry) => entry.time.isAfter(now)) ?? ordered.first;
    var remaining = next.time.difference(now);
    if (remaining.isNegative) {
      remaining = Duration.zero;
    }
    return PrayerSnapshot(current: current, next: next, remaining: remaining);
  }

  DateTime get currentLocalDateTime {
    final zoneId = _resolvedLocation?.timeZoneId ?? _deviceTimeZoneId;
    return _naiveFromTz(tz.TZDateTime.now(_lookupLocation(zoneId)));
  }

  double? get qiblaDirection {
    final location = _resolvedLocation;
    if (location == null) {
      return null;
    }
    return Qibla(Coordinates(location.latitude, location.longitude)).direction;
  }

  String get qiblaCompassPoint {
    final bearing = qiblaDirection ?? 0;
    const points = <String>[
      'North',
      'North-east',
      'East',
      'South-east',
      'South',
      'South-west',
      'West',
      'North-west',
    ];
    final index = (((bearing % 360) / 45).round()) % points.length;
    return points[index];
  }

  String get notificationStatus {
    if (!_platformReadiness.notificationSchedulingSupported) {
      return _platformReadiness.notificationDetail;
    }
    if (!_settings.notificationsEnabled) {
      return 'Prayer reminders are off.';
    }
    if (!_notificationPermissions.fullyGranted) {
      return _notificationPermissions.detail;
    }
    return 'Prayer reminders are active with local device scheduling.';
  }

  String get selectedSurahEnglishName => quran.getSurahNameEnglish(_selectedSurah);
  String get selectedSurahArabicName => quran.getSurahNameArabic(_selectedSurah);
  int get selectedSurahVerseCount => quran.getVerseCount(_selectedSurah);
  String get selectedSurahPlace => quran.getPlaceOfRevelation(_selectedSurah);
  int get selectedSurahPage => quran.getPageNumber(_selectedSurah, 1);

  String get hijriDateLabel {
    HijriCalendar.setLocal('en');
    final hijri = HijriCalendar.fromDate(currentLocalDateTime);
    return '${hijri.getLongMonthName()} ${hijri.hDay}, ${hijri.hYear} AH';
  }

  int? get ramadanDay {
    HijriCalendar.setLocal('en');
    final hijri = HijriCalendar.fromDate(currentLocalDateTime);
    return hijri.hMonth == 9 ? hijri.hDay : null;
  }

  bool get isAudioLoading => _playbackState.isLoading;
  bool get isAudioPlaying => _playbackState.isPlaying;

  Future<void> bootstrap() async {
    _setBootstrapStage(StartupStage.prayerSchedule);
    _preferences = await SharedPreferences.getInstance();
    _progressRepository = SharedPreferencesProgressRepository(_preferences!);
    _loadSettings();
    await _configureTimeZones();

    _selectedQuranView = _settings.defaultQuranView;
    _selectedCompanionSection = _settings.companionLastTab;

    _setBootstrapStage(StartupStage.quranJourney);
    _quranChallenge = await _progressRepository!.loadQuranChallenge(
      dailyGoal: _settings.dailyPageGoal,
    );
    _tasbihState = await _progressRepository!.loadTasbihState();
    _fastingState = await _progressRepository!.loadFastingState();
    _selectedPage = _quranChallenge.lastReadPage;

    await reminderScheduler.initialize(onResponse: _handleNotificationResponse);
    _notificationPermissions = await reminderScheduler.getPermissionSnapshot();
    _refreshPlatformReadiness();
    _attachAudioListeners();

    _setBootstrapStage(StartupStage.locationQibla);
    await refreshAll(silent: true, allowBootstrapStaging: true);

    _startTicker();
    _startupStage = StartupStage.ready;
    _isBootstrapping = false;
    notifyListeners();
  }

  Future<void> refreshAll({
    bool silent = false,
    bool forceHighAccuracy = false,
    bool allowBootstrapStaging = false,
  }) async {
    if (!silent) {
      _isRefreshing = true;
      notifyListeners();
    }

    final preset = _findPreset(_settings.presetCityId);

    try {
      _statusMessage = null;

      if (_settings.locationMode == AppLocationMode.preset) {
        _resolvedLocation = locationResolver.resolvePreset(preset);
      } else {
        if (allowBootstrapStaging &&
            _settings.locationAccuracyMode == AppLocationAccuracyMode.highAccuracyOnDemand) {
          final cached = await locationResolver.resolveLastKnownDevice(
            fallbackPreset: preset,
            deviceTimeZoneId: _deviceTimeZoneId,
          );
          if (cached != null) {
            _resolvedLocation = cached;
            _plans = _buildPlans(cached, DateTime.now());
            notifyListeners();
          }
        }

        try {
          _resolvedLocation = await locationResolver.resolveCurrentDevice(
            fallbackPreset: preset,
            deviceTimeZoneId: _deviceTimeZoneId,
            highAccuracy: forceHighAccuracy ||
                _settings.locationAccuracyMode == AppLocationAccuracyMode.highAccuracyOnDemand,
          );
        } catch (error) {
          _statusMessage = '$error';
          _resolvedLocation ??= _withLocationFallback(
            locationResolver.resolvePreset(preset),
            '$error',
          );
        }
      }

      _resolvedLocation ??= locationResolver.resolvePreset(preset);
      _plans = _buildPlans(_resolvedLocation!, DateTime.now());

      if (_settings.notificationsEnabled) {
        await _rescheduleNotifications();
      } else {
        await reminderScheduler.cancelAll();
      }
    } catch (error) {
      _statusMessage = '$error';
    } finally {
      _isRefreshing = false;
      if (!_isBootstrapping || !silent) {
        notifyListeners();
      }
    }
  }

  Future<void> refreshLocationForQibla() async {
    await refreshAll(silent: false, forceHighAccuracy: true);
  }

  Future<void> searchQuran(String query) async {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _searchResults = const <QuranSearchResult>[];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    final normalized = query.trim().toLowerCase();
    final results = <QuranSearchResult>[];

    await Future<void>(() {
      for (var surah = 1; surah <= quran.totalSurahCount; surah++) {
        if (results.length >= 40) {
          break;
        }

        final surahMatch = quran.getSurahNameEnglish(surah).toLowerCase().contains(normalized) ||
            quran.getSurahNameArabic(surah).contains(query.trim());

        for (var verse = 1; verse <= quran.getVerseCount(surah); verse++) {
          final arabic = quran.getVerse(surah, verse);
          final translation = quran.getVerseTranslation(
            surah,
            verse,
            translation: _settings.translation.toQuran(),
          );
          final isMatch = surahMatch ||
              arabic.contains(query.trim()) ||
              translation.toLowerCase().contains(normalized);
          if (isMatch) {
            results.add(
              QuranSearchResult(
                surah: surah,
                verse: verse,
                page: quran.getPageNumber(surah, verse),
                surahName: quran.getSurahNameEnglish(surah),
                arabic: arabic,
                translation: translation,
              ),
            );
          }
          if (results.length >= 40) {
            break;
          }
        }
      }
    });

    _searchResults = results;
    _isSearching = false;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = const <QuranSearchResult>[];
    if (_selectedQuranView == QuranViewMode.search) {
      _selectedQuranView = _settings.defaultQuranView;
    }
    notifyListeners();
  }

  void setSelectedQuranView(QuranViewMode mode) {
    _selectedQuranView = mode;
    notifyListeners();
  }

  Future<void> openContinueReading() async {
    _selectedQuranView = QuranViewMode.continueReading;
    await selectPage(_quranChallenge.lastReadPage);
  }

  Future<void> selectPage(int page, {bool markRead = true}) async {
    _selectedPage = page.clamp(1, quran.totalPagesCount);
    final pageData = quran.getPageData(_selectedPage);
    if (pageData.isNotEmpty && pageData.first is Map) {
      _selectedSurah = (pageData.first as Map)['surah'] as int? ?? _selectedSurah;
    }
    _highlightedVerse = null;
    if (markRead) {
      await recordPageRead(_selectedPage);
    } else {
      notifyListeners();
    }
  }

  Future<void> stepPage(int delta) async {
    await selectPage((_selectedPage + delta).clamp(1, quran.totalPagesCount));
  }

  Future<void> selectSurah(int surah, {int? verse, bool markRead = true}) async {
    _selectedSurah = surah.clamp(1, quran.totalSurahCount);
    _highlightedVerse = verse;
    _selectedPage = quran.getPageNumber(_selectedSurah, verse ?? 1);
    if (markRead) {
      await recordPageRead(_selectedPage);
    } else {
      notifyListeners();
    }
  }

  Future<void> openSearchResult(QuranSearchResult result) async {
    _selectedSurah = result.surah;
    _selectedPage = result.page;
    _highlightedVerse = result.verse;
    _selectedQuranView = QuranViewMode.bySurah;
    await recordPageRead(result.page);
  }

  Future<void> recordPageRead(int page) async {
    final now = currentLocalDateTime;
    final today = DateTime(now.year, now.month, now.day);
    final history = _quranChallenge.history.toList();
    final index = history.indexWhere((entry) => _sameDate(entry.day, today));
    if (index >= 0) {
      final pages = history[index].pages.toSet()..add(page);
      history[index] = history[index].copyWith(
        pages: pages.toList()..sort(),
        lastReadPage: page,
      );
    } else {
      history.add(
        ReadingProgressEntry(
          day: today,
          pages: <int>[page],
          lastReadPage: page,
        ),
      );
    }

    history.sort((a, b) => a.day.compareTo(b.day));
    final boundedHistory = history.length > 180
        ? history.sublist(history.length - 180)
        : history;
    final recalculated = _recalculateChallengeState(
      _quranChallenge.copyWith(
        history: boundedHistory,
        lastReadPage: page,
        dailyGoal: _settings.dailyPageGoal,
        khatmaPlan: _quranChallenge.khatmaPlan.isActive
            ? _quranChallenge.khatmaPlan
            : _quranChallenge.khatmaPlan.copyWith(startPage: page),
      ),
    );
    _quranChallenge = recalculated;
    await _progressRepository?.saveQuranChallenge(_quranChallenge);
    notifyListeners();
  }

  Future<void> setDailyPageGoal(int goal) async {
    _settings = _settings.copyWith(dailyPageGoal: goal.clamp(1, 20));
    await _saveSettings();
    _quranChallenge = _recalculateChallengeState(
      _quranChallenge.copyWith(dailyGoal: _settings.dailyPageGoal),
    );
    await _progressRepository?.saveQuranChallenge(_quranChallenge);
    notifyListeners();
  }

  Future<void> setDefaultQuranView(QuranViewMode mode) async {
    _settings = _settings.copyWith(defaultQuranView: mode);
    _selectedQuranView = mode;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setAutoFollowPlayback(bool value) async {
    _settings = _settings.copyWith(autoFollowPlayback: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setMotionReduced(bool value) async {
    _settings = _settings.copyWith(motionReduced: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCompanionSection(CompanionSection section) async {
    _selectedCompanionSection = section;
    _settings = _settings.copyWith(companionLastTab: section);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setKhatmaTargetDate(DateTime? targetDate) async {
    final today = DateTime(
      currentLocalDateTime.year,
      currentLocalDateTime.month,
      currentLocalDateTime.day,
    );
    _quranChallenge = _quranChallenge.copyWith(
      khatmaPlan: targetDate == null
          ? KhatmaPlan.empty
          : KhatmaPlan(
              targetDate: DateTime(targetDate.year, targetDate.month, targetDate.day),
              startDate: today,
              startPage: _quranChallenge.lastReadPage,
            ),
    );
    await _progressRepository?.saveQuranChallenge(_quranChallenge);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _settings = _settings.copyWith(darkMode: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (!notificationsSupported) {
      return;
    }

    if (!value) {
      _settings = _settings.copyWith(notificationsEnabled: false);
      await _saveSettings();
      await reminderScheduler.cancelAll();
      _notificationPermissions = await reminderScheduler.getPermissionSnapshot();
      _refreshPlatformReadiness();
      notifyListeners();
      return;
    }

    final permissions = await reminderScheduler.requestPermissions();
    _notificationPermissions = permissions;
    _refreshPlatformReadiness();
    _settings = _settings.copyWith(notificationsEnabled: permissions.fullyGranted);
    await _saveSettings();
    if (permissions.fullyGranted) {
      await _rescheduleNotifications();
    }
    notifyListeners();
  }

  Future<void> setReminderOffset(String prayerName, int offsetMinutes) async {
    final current = _settings.perPrayerReminderConfig[prayerName] ?? PrayerReminderConfig.defaults;
    final updated = Map<String, PrayerReminderConfig>.from(_settings.perPrayerReminderConfig)
      ..[prayerName] = current.copyWith(offsetMinutes: offsetMinutes);
    _settings = _settings.copyWith(perPrayerReminderConfig: updated);
    await _saveSettings();
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setReminderEnabledForPrayer(String prayerName, bool value) async {
    final current = _settings.perPrayerReminderConfig[prayerName] ?? PrayerReminderConfig.defaults;
    final updated = Map<String, PrayerReminderConfig>.from(_settings.perPrayerReminderConfig)
      ..[prayerName] = current.copyWith(enabled: value);
    _settings = _settings.copyWith(perPrayerReminderConfig: updated);
    await _saveSettings();
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setReminderSnoozeMinutes(int minutes) async {
    _settings = _settings.copyWith(
      reminderDefaults: _settings.reminderDefaults.copyWith(snoozeMinutes: minutes),
    );
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setLocationMode(AppLocationMode mode) async {
    _settings = _settings.copyWith(locationMode: mode);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setPresetCity(String cityId) async {
    _settings = _settings.copyWith(presetCityId: cityId);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setLocationAccuracyMode(AppLocationAccuracyMode mode) async {
    _settings = _settings.copyWith(locationAccuracyMode: mode);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setCalculationMethod(AppCalculationMethod method) async {
    _settings = _settings.copyWith(calculationMethod: method);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setMadhab(AppMadhab madhab) async {
    _settings = _settings.copyWith(madhab: madhab);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setHighLatitudeRule(AppHighLatitudeRule rule) async {
    _settings = _settings.copyWith(highLatitudeRule: rule);
    await _saveSettings();
    await refreshAll();
  }

  Future<void> setTranslation(AppTranslation translation) async {
    _settings = _settings.copyWith(translation: translation);
    await _saveSettings();
    if (_searchQuery.isNotEmpty) {
      unawaited(searchQuran(_searchQuery));
    } else {
      notifyListeners();
    }
  }

  Future<void> setReciter(AppReciter reciter) async {
    _settings = _settings.copyWith(reciter: reciter);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> selectTasbihPhrase(String phrase) async {
    _tasbihState = _tasbihState.copyWith(selectedPhrase: phrase);
    await _progressRepository?.saveTasbihState(_tasbihState);
    notifyListeners();
  }

  Future<void> incrementTasbih() async {
    _tasbihState = _tasbihState.copyWith(currentCount: _tasbihState.currentCount + 1);
    await _progressRepository?.saveTasbihState(_tasbihState);
    notifyListeners();
  }

  Future<void> resetTasbih() async {
    _tasbihState = _tasbihState.copyWith(currentCount: 0);
    await _progressRepository?.saveTasbihState(_tasbihState);
    notifyListeners();
  }

  Future<void> completeTasbihSession() async {
    final count = _tasbihState.currentCount;
    if (count <= 0) {
      return;
    }

    final sessions = <TasbihSession>[
      TasbihSession(
        phrase: _tasbihState.selectedPhrase,
        count: count,
        completedAt: DateTime.now(),
      ),
      ..._tasbihState.recentSessions,
    ];
    _tasbihState = _tasbihState.copyWith(
      currentCount: 0,
      recentSessions: sessions.take(50).toList(),
    );
    await _progressRepository?.saveTasbihState(_tasbihState);
    notifyListeners();
  }

  Future<void> toggleFastLog(DateTime date, String label) async {
    final normalized = DateTime(date.year, date.month, date.day);
    final logs = _fastingState.logs.toList();
    final index =
        logs.indexWhere((entry) => _sameDate(entry.date, normalized) && entry.label == label);
    if (index >= 0) {
      logs[index] = logs[index].copyWith(completed: !logs[index].completed);
    } else {
      logs.add(FastLogEntry(date: normalized, label: label, completed: false));
    }
    logs.sort((a, b) => a.date.compareTo(b.date));
    final bounded = logs.length > 365 ? logs.sublist(logs.length - 365) : logs;
    _fastingState = _fastingState.copyWith(logs: bounded);
    await _progressRepository?.saveFastingState(_fastingState);
    notifyListeners();
  }

  List<FastLogEntry> upcomingFastSuggestions() {
    final now = currentLocalDateTime;
    final suggestions = <FastLogEntry>[];

    for (var dayOffset = 0; dayOffset < 20 && suggestions.length < 4; dayOffset++) {
      final date = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
      final weekday = date.weekday;
      final label = switch (weekday) {
        DateTime.monday => 'Monday Sunnah fast',
        DateTime.thursday => 'Thursday Sunnah fast',
        _ => '',
      };
      if (label.isNotEmpty) {
        suggestions.add(FastLogEntry(date: date, label: label, completed: false));
      }
    }

    HijriCalendar.setLocal('en');
    final hijri = HijriCalendar.fromDate(now);
    for (var offset = 0; offset < 6 && suggestions.length < 6; offset++) {
      final candidate = DateTime(now.year, now.month, now.day).add(Duration(days: offset));
      final candidateHijri = HijriCalendar.fromDate(candidate);
      if (candidateHijri.hDay == 13 || candidateHijri.hDay == 14 || candidateHijri.hDay == 15) {
        suggestions.add(FastLogEntry(date: candidate, label: 'White days fast', completed: false));
      }
      if (hijri.hMonth == 9 && suggestions.none((entry) => entry.label == 'Ramadan')) {
        suggestions.insert(
          0,
          FastLogEntry(
            date: DateTime(now.year, now.month, now.day),
            label: 'Ramadan',
            completed: false,
          ),
        );
      }
    }

    return suggestions.take(6).toList();
  }

  @override
  Future<void> playVerseAudio(int surah, int verse) async {
    final page = quran.getPageNumber(surah, verse);
    _playbackQueue = <QuranPlaybackItem>[
      QuranPlaybackItem(
        surah: surah,
        verse: verse,
        page: page,
        mode: QuranPlaybackMode.verse,
      ),
    ];
    _playbackState = QuranPlaybackState.idle.copyWith(
      mode: QuranPlaybackMode.verse,
      currentSurah: surah,
      currentVerse: verse,
      currentPage: page,
      queueLength: 1,
      currentQueueIndex: 0,
      isLoading: true,
      clearError: true,
    );
    _highlightedVerse = verse;
    _selectedSurah = surah;
    _selectedPage = page;
    notifyListeners();

    try {
      await _audioPlayer.stop();
      await _audioPlayer.setAudioSource(
        AudioSource.uri(
          Uri.parse(
            quran.getAudioURLByVerse(
              surah,
              verse,
              reciter: _settings.reciter.toQuran(),
            ),
          ),
        ),
      );
      await _audioPlayer.play();
      _syncPlaybackState();
    } catch (error) {
      _playbackState = _playbackState.copyWith(
        isLoading: false,
        isPlaying: false,
        error: '$error',
      );
      notifyListeners();
    }
  }

  @override
  Future<void> playSurahAudio(int surah, {int startVerse = 1}) async {
    final verseCount = quran.getVerseCount(surah);
    final startIndex = startVerse.clamp(1, verseCount) - 1;
    _playbackQueue = List<QuranPlaybackItem>.generate(
      verseCount,
      (index) => QuranPlaybackItem(
        surah: surah,
        verse: index + 1,
        page: quran.getPageNumber(surah, index + 1),
        mode: QuranPlaybackMode.surah,
      ),
    );
    _playbackState = QuranPlaybackState.idle.copyWith(
      mode: QuranPlaybackMode.surah,
      currentSurah: surah,
      currentVerse: startVerse,
      currentPage: quran.getPageNumber(surah, startVerse),
      queueLength: verseCount,
      currentQueueIndex: startIndex,
      isLoading: true,
      canSeekNext: verseCount > 1,
      clearError: true,
    );
    _selectedSurah = surah;
    _selectedPage = quran.getPageNumber(surah, startVerse);
    _highlightedVerse = startVerse;
    notifyListeners();

    try {
      final sources = List<AudioSource>.generate(
        verseCount,
        (index) => AudioSource.uri(
          Uri.parse(
            quran.getAudioURLByVerse(
              surah,
              index + 1,
              reciter: _settings.reciter.toQuran(),
            ),
          ),
        ),
      );
      await _audioPlayer.stop();
      await _audioPlayer.setAudioSources(
        sources,
        initialIndex: startIndex,
        preload: false,
      );
      await _audioPlayer.play();
      _syncPlaybackState();
    } catch (error) {
      _playbackState = _playbackState.copyWith(
        isLoading: false,
        isPlaying: false,
        error: '$error',
      );
      notifyListeners();
    }
  }

  @override
  Future<void> togglePlayback() async {
    if (!_playbackState.hasActiveItem) {
      return;
    }
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
    _syncPlaybackState();
  }

  @override
  Future<void> stopAudio() async {
    if (!_playbackState.hasActiveItem) {
      return;
    }
    await _audioPlayer.stop();
    _playbackState = _playbackState.copyWith(
      isPlaying: false,
      isLoading: false,
      currentQueueIndex: 0,
      canSeekPrevious: false,
      canSeekNext: _playbackQueue.length > 1,
    );
    notifyListeners();
  }

  @override
  Future<void> dismissPlayer() async {
    await _audioPlayer.stop();
    _playbackQueue = const <QuranPlaybackItem>[];
    _playbackState = QuranPlaybackState.idle;
    notifyListeners();
  }

  @override
  Future<void> playNext() async {
    if (!_playbackState.canSeekNext) {
      return;
    }
    await _audioPlayer.seekToNext();
    await _audioPlayer.play();
    _syncPlaybackState();
  }

  @override
  Future<void> playPrevious() async {
    if (!_playbackState.canSeekPrevious) {
      return;
    }
    await _audioPlayer.seekToPrevious();
    await _audioPlayer.play();
    _syncPlaybackState();
  }

  Future<void> _configureTimeZones() async {
    tz_data.initializeTimeZones();
    try {
      _deviceTimeZoneId = await _timezoneResolver.resolveLocalTimeZoneId();
      tz.setLocalLocation(_lookupLocation(_deviceTimeZoneId));
    } catch (_) {
      _deviceTimeZoneId = 'UTC';
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  Future<void> _rescheduleNotifications() async {
    _notificationPermissions = await reminderScheduler.getPermissionSnapshot();
    _refreshPlatformReadiness();
    if (!_settings.notificationsEnabled ||
        !_notificationPermissions.fullyGranted ||
        _resolvedLocation == null) {
      return;
    }

    await reminderScheduler.reschedule(
      plans: _plans,
      location: _resolvedLocation!,
      settings: _settings,
      now: currentLocalDateTime,
    );
    _notificationPermissions = await reminderScheduler.getPermissionSnapshot();
    _refreshPlatformReadiness();
  }

  Future<void> _handleNotificationResponse(NotificationResponse response) async {
    if (response.actionId != 'snooze') {
      return;
    }
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      return;
    }
    final decoded = jsonDecode(payload);
    if (decoded is! Map) {
      return;
    }
    final data = Map<String, Object?>.from(decoded);
    final prayerLabel = data['prayerLabel'] as String? ?? 'Prayer';
    final locationLabel =
        data['locationLabel'] as String? ?? (_resolvedLocation?.label ?? 'your area');
    final timeZoneId =
        data['timeZoneId'] as String? ?? (_resolvedLocation?.timeZoneId ?? _deviceTimeZoneId);
    final scheduledFor = currentLocalDateTime.add(
      Duration(minutes: _settings.reminderDefaults.snoozeMinutes),
    );
    await reminderScheduler.scheduleSnooze(
      prayerLabel: prayerLabel,
      scheduledFor: scheduledFor,
      locationLabel: locationLabel,
      timeZoneId: timeZoneId,
    );
  }

  List<PrayerDayPlan> _buildPlans(LocationSnapshot location, DateTime reference) {
    final zone = _lookupLocation(location.timeZoneId);
    final start = tz.TZDateTime.from(reference, zone);

    return List<PrayerDayPlan>.generate(
      8,
      (index) => _buildPlanForDay(
        location,
        tz.TZDateTime(zone, start.year, start.month, start.day).add(Duration(days: index - 1)),
      ),
    );
  }

  PrayerDayPlan _buildPlanForDay(LocationSnapshot location, tz.TZDateTime localDay) {
    final parameters = _settings.calculationMethod.toParameters();
    parameters.madhab = _settings.madhab.toAdhan();
    parameters.highLatitudeRule = _settings.highLatitudeRule.toAdhan();

    final prayerTimes = PrayerTimes.utcOffset(
      Coordinates(location.latitude, location.longitude),
      DateComponents(localDay.year, localDay.month, localDay.day),
      parameters,
      localDay.timeZoneOffset,
    );

    DateTime entryTime(DateTime time) => DateTime(
          time.year,
          time.month,
          time.day,
          time.hour,
          time.minute,
        );

    HijriCalendar.setLocal('en');
    final hijri = HijriCalendar.fromDate(DateTime(localDay.year, localDay.month, localDay.day));
    final hijriLabel = '${hijri.getLongMonthName()} ${hijri.hDay}, ${hijri.hYear} AH';

    return PrayerDayPlan(
      localDate: DateTime(localDay.year, localDay.month, localDay.day),
      timeZoneId: location.timeZoneId,
      hijriLabel: hijriLabel,
      prayers: <PrayerEntry>[
        PrayerEntry(
          prayer: Prayer.fajr,
          label: 'Fajr',
          time: entryTime(prayerTimes.fajr),
          caption: 'First light',
        ),
        PrayerEntry(
          prayer: Prayer.sunrise,
          label: 'Sunrise',
          time: entryTime(prayerTimes.sunrise),
          caption: 'Beginning of day',
        ),
        PrayerEntry(
          prayer: Prayer.dhuhr,
          label: 'Dhuhr',
          time: entryTime(prayerTimes.dhuhr),
          caption: 'Solar noon',
        ),
        PrayerEntry(
          prayer: Prayer.asr,
          label: 'Asr',
          time: entryTime(prayerTimes.asr),
          caption: 'Afternoon prayer',
        ),
        PrayerEntry(
          prayer: Prayer.maghrib,
          label: 'Maghrib',
          time: entryTime(prayerTimes.maghrib),
          caption: 'At sunset',
        ),
        PrayerEntry(
          prayer: Prayer.isha,
          label: 'Isha',
          time: entryTime(prayerTimes.isha),
          caption: 'Night prayer',
        ),
      ],
    );
  }

  QuranChallengeState _recalculateChallengeState(QuranChallengeState state) {
    final history = state.history.toList()..sort((a, b) => a.day.compareTo(b.day));
    final today = DateTime(
      currentLocalDateTime.year,
      currentLocalDateTime.month,
      currentLocalDateTime.day,
    );
    final todayEntry = history.firstWhereOrNull((entry) => _sameDate(entry.day, today));
    final streak = _calculateStreak(history, state.dailyGoal, today);
    final bestStreak = _calculateBestStreak(history, state.dailyGoal);
    return state.copyWith(
      history: history,
      pagesCompletedToday: todayEntry?.pagesReadCount ?? 0,
      streakCount: streak,
      bestStreak: bestStreak,
      dailyGoal: state.dailyGoal.clamp(1, 20),
      lastReadPage: state.lastReadPage.clamp(1, quran.totalPagesCount),
    );
  }

  int _calculateStreak(List<ReadingProgressEntry> history, int goal, DateTime today) {
    var streak = 0;
    for (var cursor = today;; cursor = cursor.subtract(const Duration(days: 1))) {
      final entry = history.firstWhereOrNull((item) => _sameDate(item.day, cursor));
      if (entry == null || !entry.completedGoal(goal)) {
        break;
      }
      streak += 1;
    }
    return streak;
  }

  int _calculateBestStreak(List<ReadingProgressEntry> history, int goal) {
    var best = 0;
    var current = 0;
    DateTime? lastDay;
    for (final entry in history) {
      if (!entry.completedGoal(goal)) {
        current = 0;
        lastDay = null;
        continue;
      }
      if (lastDay == null || entry.day.difference(lastDay).inDays == 1) {
        current += 1;
      } else {
        current = 1;
      }
      if (current > best) {
        best = current;
      }
      lastDay = entry.day;
    }
    return best;
  }

  void _loadSettings() {
    final raw = _preferences?.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return;
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      _settings = AppSettings.fromMap(decoded);
    } else if (decoded is Map) {
      _settings = AppSettings.fromMap(Map<String, Object?>.from(decoded));
    }
  }

  Future<void> _saveSettings() async {
    await _preferences?.setString(_settingsKey, jsonEncode(_settings.toMap()));
  }

  tz.Location _lookupLocation(String zoneId) {
    try {
      return tz.getLocation(zoneId);
    } catch (_) {
      return tz.getLocation('UTC');
    }
  }

  CityPreset _findPreset(String id) {
    return cityPresets.firstWhereOrNull((preset) => preset.id == id) ?? cityPresets.first;
  }

  LocationSnapshot _withLocationFallback(LocationSnapshot snapshot, String reason) {
    return LocationSnapshot(
      label: snapshot.label,
      detail: snapshot.detail,
      latitude: snapshot.latitude,
      longitude: snapshot.longitude,
      timeZoneId: snapshot.timeZoneId,
      source: snapshot.source,
      timestamp: snapshot.timestamp,
      accuracyMeters: snapshot.accuracyMeters,
      fallbackReason: reason,
    );
  }

  DateTime _naiveFromTz(tz.TZDateTime dateTime) {
    return DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _attachAudioListeners() {
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((_) {
      _syncPlaybackState();
    });
    _playerIndexSubscription = _audioPlayer.currentIndexStream.listen((_) {
      _syncPlaybackState();
    });
  }

  void _syncPlaybackState() {
    if (_playbackQueue.isEmpty) {
      _playbackState = QuranPlaybackState.idle;
      notifyListeners();
      return;
    }

    final index =
        (_audioPlayer.currentIndex ?? _playbackState.currentQueueIndex).clamp(0, _playbackQueue.length - 1);
    final item = _playbackQueue[index];
    _playbackState = _playbackState.copyWith(
      mode: item.mode,
      currentSurah: item.surah,
      currentVerse: item.verse,
      currentPage: item.page,
      queueLength: _playbackQueue.length,
      currentQueueIndex: index,
      isPlaying: _audioPlayer.playing,
      isLoading: _audioPlayer.processingState == ProcessingState.loading ||
          _audioPlayer.processingState == ProcessingState.buffering,
      canSeekPrevious: index > 0,
      canSeekNext: index < _playbackQueue.length - 1,
      clearError: true,
    );
    _selectedSurah = item.surah;
    _selectedPage = item.page;
    _highlightedVerse = item.verse;
    notifyListeners();
  }

  void _setBootstrapStage(StartupStage stage) {
    _startupStage = stage;
    notifyListeners();
  }

  void _refreshPlatformReadiness() {
    if (kIsWeb) {
      _platformReadiness = PlatformReadiness(
        notificationSchedulingSupported: false,
        notificationDetail: 'Web keeps prayer times and Quran available, but exact local prayer alerts are unavailable.',
        exactAlarmControlSupported: false,
        exactAlarmDetail: 'Exact alarm controls do not apply on web.',
        compassSensorSupported: false,
        compassDetail: 'Web uses the precise computed Qibla bearing instead of a live heading sensor.',
        nativeDesktopSupported: false,
        nativeDesktopDetail: 'Web is the desktop fallback outside the native Windows build.',
      );
      return;
    }

    final platform = defaultTargetPlatform;
    final supportsCompass =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;
    final supportsExactAlarms = platform == TargetPlatform.android;
    final supportsNativeDesktop = platform == TargetPlatform.windows;

    final exactAlarmDetail = switch (platform) {
      TargetPlatform.android => _notificationPermissions.exactAlarmsGranted
          ? 'Android exact alarms are available for device-scheduled reminders.'
          : 'Android exact alarms are blocked for this app. Reminders may not fire at the intended minute.',
      TargetPlatform.iOS => 'iPhone local reminders do not expose a separate exact-alarm permission.',
      TargetPlatform.macOS => 'macOS local reminders do not expose a separate exact-alarm permission.',
      TargetPlatform.windows => 'Windows local reminders use native scheduling instead of Android exact-alarm controls.',
      TargetPlatform.fuchsia || TargetPlatform.linux => 'Exact alarm controls are unavailable on this platform.',
    };

    final compassDetail = supportsCompass
        ? 'This device class supports the live heading compass used by the Qibla instrument.'
        : 'This device class falls back to the exact computed Qibla bearing without a live heading sensor.';

    final desktopDetail = supportsNativeDesktop
        ? 'Windows native desktop is supported for installed builds and local reminders.'
        : 'Windows is the native desktop target for this release; other desktops should use the web build.';

    _platformReadiness = PlatformReadiness(
      notificationSchedulingSupported: reminderScheduler.supported,
      notificationDetail: reminderScheduler.supported
          ? _notificationPermissions.detail
          : 'This platform does not expose exact local prayer reminders.',
      exactAlarmControlSupported: supportsExactAlarms,
      exactAlarmDetail: exactAlarmDetail,
      compassSensorSupported: supportsCompass,
      compassDetail: compassDetail,
      nativeDesktopSupported: supportsNativeDesktop,
      nativeDesktopDetail: desktopDetail,
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_plans.isEmpty) {
        return;
      }
      final now = currentLocalDateTime;
      final todayExists = _plans.any((plan) => _sameDate(plan.localDate, now));
      if (!todayExists) {
        unawaited(refreshAll(silent: true));
      } else {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _playerStateSubscription?.cancel();
    _playerIndexSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
