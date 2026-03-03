import 'package:adhan/adhan.dart';
import 'package:collection/collection.dart';
import 'package:quran/quran.dart' as quran;

const List<int> allowedReminderOffsets = <int>[0, 5, 10, 15, 20, 30];
const List<int> allowedSnoozeMinutes = <int>[5, 10, 15];
const List<Prayer> supportedReminderPrayers = <Prayer>[
  Prayer.fajr,
  Prayer.dhuhr,
  Prayer.asr,
  Prayer.maghrib,
  Prayer.isha,
];

enum StartupStage {
  prayerSchedule,
  quranJourney,
  locationQibla,
  ready,
}

extension StartupStageX on StartupStage {
  String get label {
    switch (this) {
      case StartupStage.prayerSchedule:
        return 'Preparing prayer schedule';
      case StartupStage.quranJourney:
        return 'Loading Quran journey';
      case StartupStage.locationQibla:
        return 'Resolving location and Qibla';
      case StartupStage.ready:
        return 'Ready';
    }
  }

  String get subtitle {
    switch (this) {
      case StartupStage.prayerSchedule:
        return 'Applying prayer method, madhab, and local schedule defaults.';
      case StartupStage.quranJourney:
        return 'Restoring reading progress, reciter state, and local worship history.';
      case StartupStage.locationQibla:
        return 'Resolving timezone, current location, reminders, and Qibla bearing.';
      case StartupStage.ready:
        return 'The local experience is ready.';
    }
  }
}

enum AppCalculationMethod {
  muslimWorldLeague,
  egyptianGeneralAuthority,
  northAmerica,
  ummAlQura,
  karachi,
  tehran,
  jafari,
  gulfRegion,
  qatar,
  kuwait,
  turkey,
  france,
  singapore,
  malaysia,
  moonsightingCommittee,
}

extension AppCalculationMethodX on AppCalculationMethod {
  String get label {
    switch (this) {
      case AppCalculationMethod.muslimWorldLeague:
        return 'Muslim World League';
      case AppCalculationMethod.egyptianGeneralAuthority:
        return 'Egyptian General Authority';
      case AppCalculationMethod.northAmerica:
        return 'ISNA / North America';
      case AppCalculationMethod.ummAlQura:
        return 'Umm al-Qura';
      case AppCalculationMethod.karachi:
        return 'University of Karachi';
      case AppCalculationMethod.tehran:
        return 'Institute of Geophysics, Tehran';
      case AppCalculationMethod.jafari:
        return 'Shia Ithna-Ashari (Jafari)';
      case AppCalculationMethod.gulfRegion:
        return 'Gulf Region';
      case AppCalculationMethod.qatar:
        return 'Qatar';
      case AppCalculationMethod.kuwait:
        return 'Kuwait';
      case AppCalculationMethod.turkey:
        return 'Turkey (Diyanet)';
      case AppCalculationMethod.france:
        return 'France (UOIF)';
      case AppCalculationMethod.singapore:
        return 'Singapore (MUIS)';
      case AppCalculationMethod.malaysia:
        return 'Malaysia (JAKIM)';
      case AppCalculationMethod.moonsightingCommittee:
        return 'Moonsighting Committee';
    }
  }

  String get shortDetail {
    switch (this) {
      case AppCalculationMethod.muslimWorldLeague:
        return '18 deg fajr, 17 deg isha';
      case AppCalculationMethod.egyptianGeneralAuthority:
        return '19.5 deg fajr, 17.5 deg isha';
      case AppCalculationMethod.northAmerica:
        return '15 deg fajr, 15 deg isha';
      case AppCalculationMethod.ummAlQura:
        return '18.5 deg fajr, 90 min isha';
      case AppCalculationMethod.karachi:
        return '18 deg fajr, 18 deg isha';
      case AppCalculationMethod.tehran:
        return '17.7 deg fajr, 14 deg isha';
      case AppCalculationMethod.jafari:
        return '16 deg fajr, 14 deg isha';
      case AppCalculationMethod.gulfRegion:
        return '19.5 deg fajr, 90 min isha';
      case AppCalculationMethod.qatar:
        return '18 deg fajr, 90 min isha';
      case AppCalculationMethod.kuwait:
        return '18 deg fajr, 17.5 deg isha';
      case AppCalculationMethod.turkey:
        return '18 deg fajr, 17 deg isha';
      case AppCalculationMethod.france:
        return '12 deg fajr, 12 deg isha';
      case AppCalculationMethod.singapore:
      case AppCalculationMethod.malaysia:
        return '20 deg fajr, 18 deg isha';
      case AppCalculationMethod.moonsightingCommittee:
        return 'Season and latitude aware';
    }
  }

  CalculationParameters toParameters() {
    switch (this) {
      case AppCalculationMethod.muslimWorldLeague:
        return CalculationMethod.muslim_world_league.getParameters();
      case AppCalculationMethod.egyptianGeneralAuthority:
        return CalculationMethod.egyptian.getParameters();
      case AppCalculationMethod.northAmerica:
        return CalculationMethod.north_america.getParameters();
      case AppCalculationMethod.ummAlQura:
        return CalculationMethod.umm_al_qura.getParameters();
      case AppCalculationMethod.karachi:
        return CalculationMethod.karachi.getParameters();
      case AppCalculationMethod.tehran:
        return CalculationMethod.tehran.getParameters();
      case AppCalculationMethod.jafari:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 16,
          maghribAngle: 4,
          ishaAngle: 14,
        );
      case AppCalculationMethod.gulfRegion:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 19.5,
          ishaInterval: 90,
        );
      case AppCalculationMethod.qatar:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 18,
          ishaInterval: 90,
        );
      case AppCalculationMethod.kuwait:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 18,
          ishaAngle: 17.5,
        );
      case AppCalculationMethod.turkey:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 18,
          ishaAngle: 17,
        );
      case AppCalculationMethod.france:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 12,
          ishaAngle: 12,
        );
      case AppCalculationMethod.singapore:
      case AppCalculationMethod.malaysia:
        return CalculationParameters(
          method: CalculationMethod.other,
          fajrAngle: 20,
          ishaAngle: 18,
        );
      case AppCalculationMethod.moonsightingCommittee:
        return CalculationMethod.moon_sighting_committee.getParameters();
    }
  }
}

enum AppMadhab { shafi, hanafi }

extension AppMadhabX on AppMadhab {
  String get label => this == AppMadhab.shafi ? 'Shafi / Maliki / Hanbali' : 'Hanafi';

  Madhab toAdhan() => this == AppMadhab.shafi ? Madhab.shafi : Madhab.hanafi;
}

enum AppHighLatitudeRule { middleOfTheNight, seventhOfTheNight, angleBased }

extension AppHighLatitudeRuleX on AppHighLatitudeRule {
  String get label {
    switch (this) {
      case AppHighLatitudeRule.middleOfTheNight:
        return 'Middle of the night';
      case AppHighLatitudeRule.seventhOfTheNight:
        return 'One seventh of the night';
      case AppHighLatitudeRule.angleBased:
        return 'Angle based';
    }
  }

  HighLatitudeRule toAdhan() {
    switch (this) {
      case AppHighLatitudeRule.middleOfTheNight:
        return HighLatitudeRule.middle_of_the_night;
      case AppHighLatitudeRule.seventhOfTheNight:
        return HighLatitudeRule.seventh_of_the_night;
      case AppHighLatitudeRule.angleBased:
        return HighLatitudeRule.twilight_angle;
    }
  }
}

enum AppLocationMode { device, preset }

extension AppLocationModeX on AppLocationMode {
  String get label => this == AppLocationMode.device ? 'Current device location' : 'Preset city';
}

enum AppLocationAccuracyMode { balanced, highAccuracyOnDemand }

extension AppLocationAccuracyModeX on AppLocationAccuracyMode {
  String get label {
    switch (this) {
      case AppLocationAccuracyMode.balanced:
        return 'Balanced';
      case AppLocationAccuracyMode.highAccuracyOnDemand:
        return 'High accuracy on demand';
    }
  }

  String get subtitle {
    switch (this) {
      case AppLocationAccuracyMode.balanced:
        return 'Use a moderate live fix unless Qibla or manual refresh asks for more.';
      case AppLocationAccuracyMode.highAccuracyOnDemand:
        return 'Use last known first, then request a stronger fix when precision matters.';
    }
  }
}

enum AppTranslation { saheehInternational, clearQuran }

extension AppTranslationX on AppTranslation {
  String get label =>
      this == AppTranslation.saheehInternational ? 'Saheeh International' : 'The Clear Quran';

  quran.Translation toQuran() {
    switch (this) {
      case AppTranslation.saheehInternational:
        return quran.Translation.enSaheeh;
      case AppTranslation.clearQuran:
        return quran.Translation.enClearQuran;
    }
  }
}

enum AppReciter { alafasy, husary, maher }

extension AppReciterX on AppReciter {
  String get label {
    switch (this) {
      case AppReciter.alafasy:
        return 'Mishary Alafasy';
      case AppReciter.husary:
        return 'Mahmoud Khalil Al-Husary';
      case AppReciter.maher:
        return 'Maher Al Muaiqly';
    }
  }

  quran.Reciter toQuran() {
    switch (this) {
      case AppReciter.alafasy:
        return quran.Reciter.arAlafasy;
      case AppReciter.husary:
        return quran.Reciter.arHusary;
      case AppReciter.maher:
        return quran.Reciter.arMaherMuaiqly;
    }
  }
}

enum DhikrCategory { morning, evening, travel, sleep }

extension DhikrCategoryX on DhikrCategory {
  String get label {
    switch (this) {
      case DhikrCategory.morning:
        return 'Morning';
      case DhikrCategory.evening:
        return 'Evening';
      case DhikrCategory.travel:
        return 'Travel';
      case DhikrCategory.sleep:
        return 'Sleep';
    }
  }
}

enum QuranViewMode { continueReading, byPage, bySurah, search }

extension QuranViewModeX on QuranViewMode {
  String get label {
    switch (this) {
      case QuranViewMode.continueReading:
        return 'Continue';
      case QuranViewMode.byPage:
        return 'By page';
      case QuranViewMode.bySurah:
        return 'By surah';
      case QuranViewMode.search:
        return 'Search';
    }
  }
}

enum CompanionSection { adhkar, tasbih, khatma, fasting }

extension CompanionSectionX on CompanionSection {
  String get label {
    switch (this) {
      case CompanionSection.adhkar:
        return 'Adhkar';
      case CompanionSection.tasbih:
        return 'Tasbih';
      case CompanionSection.khatma:
        return 'Khatma';
      case CompanionSection.fasting:
        return 'Fasting';
    }
  }
}

enum LocationSnapshotSource { freshDevice, lastKnownDevice, preset }

extension LocationSnapshotSourceX on LocationSnapshotSource {
  String get label {
    switch (this) {
      case LocationSnapshotSource.freshDevice:
        return 'Fresh GPS';
      case LocationSnapshotSource.lastKnownDevice:
        return 'Cached device fix';
      case LocationSnapshotSource.preset:
        return 'Preset city';
    }
  }
}

class PrayerReminderConfig {
  const PrayerReminderConfig({
    required this.enabled,
    required this.offsetMinutes,
  });

  final bool enabled;
  final int offsetMinutes;

  static const PrayerReminderConfig defaults = PrayerReminderConfig(
    enabled: true,
    offsetMinutes: 0,
  );

  PrayerReminderConfig copyWith({
    bool? enabled,
    int? offsetMinutes,
  }) {
    return PrayerReminderConfig(
      enabled: enabled ?? this.enabled,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'enabled': enabled,
      'offsetMinutes': offsetMinutes,
    };
  }

  factory PrayerReminderConfig.fromMap(Map<String, Object?> map) {
    final offset = map['offsetMinutes'] as int? ?? defaults.offsetMinutes;
    return PrayerReminderConfig(
      enabled: map['enabled'] as bool? ?? defaults.enabled,
      offsetMinutes: allowedReminderOffsets.contains(offset) ? offset : defaults.offsetMinutes,
    );
  }
}

class ReminderDefaults {
  const ReminderDefaults({
    required this.snoozeMinutes,
  });

  final int snoozeMinutes;

  static const ReminderDefaults defaults = ReminderDefaults(snoozeMinutes: 10);

  ReminderDefaults copyWith({
    int? snoozeMinutes,
  }) {
    return ReminderDefaults(
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'snoozeMinutes': snoozeMinutes,
    };
  }

  factory ReminderDefaults.fromMap(Map<String, Object?> map) {
    final raw = map['snoozeMinutes'] as int? ?? defaults.snoozeMinutes;
    return ReminderDefaults(
      snoozeMinutes: allowedSnoozeMinutes.contains(raw) ? raw : defaults.snoozeMinutes,
    );
  }
}

class AppSettings {
  const AppSettings({
    required this.darkMode,
    required this.notificationsEnabled,
    required this.locationMode,
    required this.presetCityId,
    required this.calculationMethod,
    required this.madhab,
    required this.highLatitudeRule,
    required this.translation,
    required this.reciter,
    required this.dailyPageGoal,
    required this.defaultQuranView,
    required this.autoFollowPlayback,
    required this.motionReduced,
    required this.locationAccuracyMode,
    required this.reminderDefaults,
    required this.perPrayerReminderConfig,
    required this.companionLastTab,
  });

  const AppSettings.defaults()
      : darkMode = true,
        notificationsEnabled = false,
        locationMode = AppLocationMode.device,
        presetCityId = 'new_york',
        calculationMethod = AppCalculationMethod.muslimWorldLeague,
        madhab = AppMadhab.shafi,
        highLatitudeRule = AppHighLatitudeRule.middleOfTheNight,
        translation = AppTranslation.saheehInternational,
        reciter = AppReciter.alafasy,
        dailyPageGoal = 2,
        defaultQuranView = QuranViewMode.continueReading,
        autoFollowPlayback = true,
        motionReduced = false,
        locationAccuracyMode = AppLocationAccuracyMode.highAccuracyOnDemand,
        reminderDefaults = ReminderDefaults.defaults,
        perPrayerReminderConfig = const <String, PrayerReminderConfig>{
          'fajr': PrayerReminderConfig.defaults,
          'dhuhr': PrayerReminderConfig.defaults,
          'asr': PrayerReminderConfig.defaults,
          'maghrib': PrayerReminderConfig.defaults,
          'isha': PrayerReminderConfig.defaults,
        },
        companionLastTab = CompanionSection.adhkar;

  final bool darkMode;
  final bool notificationsEnabled;
  final AppLocationMode locationMode;
  final String presetCityId;
  final AppCalculationMethod calculationMethod;
  final AppMadhab madhab;
  final AppHighLatitudeRule highLatitudeRule;
  final AppTranslation translation;
  final AppReciter reciter;
  final int dailyPageGoal;
  final QuranViewMode defaultQuranView;
  final bool autoFollowPlayback;
  final bool motionReduced;
  final AppLocationAccuracyMode locationAccuracyMode;
  final ReminderDefaults reminderDefaults;
  final Map<String, PrayerReminderConfig> perPrayerReminderConfig;
  final CompanionSection companionLastTab;

  AppSettings copyWith({
    bool? darkMode,
    bool? notificationsEnabled,
    AppLocationMode? locationMode,
    String? presetCityId,
    AppCalculationMethod? calculationMethod,
    AppMadhab? madhab,
    AppHighLatitudeRule? highLatitudeRule,
    AppTranslation? translation,
    AppReciter? reciter,
    int? dailyPageGoal,
    QuranViewMode? defaultQuranView,
    bool? autoFollowPlayback,
    bool? motionReduced,
    AppLocationAccuracyMode? locationAccuracyMode,
    ReminderDefaults? reminderDefaults,
    Map<String, PrayerReminderConfig>? perPrayerReminderConfig,
    CompanionSection? companionLastTab,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      locationMode: locationMode ?? this.locationMode,
      presetCityId: presetCityId ?? this.presetCityId,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
      translation: translation ?? this.translation,
      reciter: reciter ?? this.reciter,
      dailyPageGoal: dailyPageGoal ?? this.dailyPageGoal,
      defaultQuranView: defaultQuranView ?? this.defaultQuranView,
      autoFollowPlayback: autoFollowPlayback ?? this.autoFollowPlayback,
      motionReduced: motionReduced ?? this.motionReduced,
      locationAccuracyMode: locationAccuracyMode ?? this.locationAccuracyMode,
      reminderDefaults: reminderDefaults ?? this.reminderDefaults,
      perPrayerReminderConfig: perPrayerReminderConfig ?? this.perPrayerReminderConfig,
      companionLastTab: companionLastTab ?? this.companionLastTab,
    );
  }

  Map<String, Object> toMap() {
    return <String, Object>{
      'darkMode': darkMode,
      'notificationsEnabled': notificationsEnabled,
      'locationMode': locationMode.name,
      'presetCityId': presetCityId,
      'calculationMethod': calculationMethod.name,
      'madhab': madhab.name,
      'highLatitudeRule': highLatitudeRule.name,
      'translation': translation.name,
      'reciter': reciter.name,
      'dailyPageGoal': dailyPageGoal,
      'defaultQuranView': defaultQuranView.name,
      'autoFollowPlayback': autoFollowPlayback,
      'motionReduced': motionReduced,
      'locationAccuracyMode': locationAccuracyMode.name,
      'reminderDefaults': reminderDefaults.toMap(),
      'perPrayerReminderConfig': perPrayerReminderConfig.map(
        (key, value) => MapEntry<String, Object>(key, value.toMap()),
      ),
      'companionLastTab': companionLastTab.name,
    };
  }

  factory AppSettings.fromMap(Map<String, Object?> map) {
    T enumValue<T extends Enum>(Iterable<T> values, Object? raw, T fallback) {
      if (raw is! String) {
        return fallback;
      }
      return values.firstWhereOrNull((value) => value.name == raw) ?? fallback;
    }

    final reminderConfigMap = <String, PrayerReminderConfig>{
      for (final prayer in supportedReminderPrayers)
        prayerKey(prayer): const AppSettings.defaults().perPrayerReminderConfig[prayerKey(prayer)] ??
            PrayerReminderConfig.defaults,
    };
    final rawConfigs = map['perPrayerReminderConfig'];
    if (rawConfigs is Map) {
      for (final entry in rawConfigs.entries) {
        if (entry.key is String && entry.value is Map<String, Object?>) {
          reminderConfigMap[entry.key as String] = PrayerReminderConfig.fromMap(
            entry.value as Map<String, Object?>,
          );
        } else if (entry.key is String && entry.value is Map) {
          reminderConfigMap[entry.key as String] = PrayerReminderConfig.fromMap(
            Map<String, Object?>.from(entry.value as Map),
          );
        }
      }
    }

    final rawReminderDefaults = map['reminderDefaults'];

    return AppSettings(
      darkMode: map['darkMode'] as bool? ?? const AppSettings.defaults().darkMode,
      notificationsEnabled:
          map['notificationsEnabled'] as bool? ?? const AppSettings.defaults().notificationsEnabled,
      locationMode: enumValue(
        AppLocationMode.values,
        map['locationMode'],
        const AppSettings.defaults().locationMode,
      ),
      presetCityId: map['presetCityId'] as String? ?? const AppSettings.defaults().presetCityId,
      calculationMethod: enumValue(
        AppCalculationMethod.values,
        map['calculationMethod'],
        const AppSettings.defaults().calculationMethod,
      ),
      madhab: enumValue(AppMadhab.values, map['madhab'], const AppSettings.defaults().madhab),
      highLatitudeRule: enumValue(
        AppHighLatitudeRule.values,
        map['highLatitudeRule'],
        const AppSettings.defaults().highLatitudeRule,
      ),
      translation: enumValue(
        AppTranslation.values,
        map['translation'],
        const AppSettings.defaults().translation,
      ),
      reciter: enumValue(AppReciter.values, map['reciter'], const AppSettings.defaults().reciter),
      dailyPageGoal: ((map['dailyPageGoal'] as int?) ?? const AppSettings.defaults().dailyPageGoal)
          .clamp(1, 20),
      defaultQuranView: enumValue(
        QuranViewMode.values,
        map['defaultQuranView'],
        const AppSettings.defaults().defaultQuranView,
      ),
      autoFollowPlayback:
          map['autoFollowPlayback'] as bool? ?? const AppSettings.defaults().autoFollowPlayback,
      motionReduced: map['motionReduced'] as bool? ?? const AppSettings.defaults().motionReduced,
      locationAccuracyMode: enumValue(
        AppLocationAccuracyMode.values,
        map['locationAccuracyMode'],
        const AppSettings.defaults().locationAccuracyMode,
      ),
      reminderDefaults: rawReminderDefaults is Map<String, Object?>
          ? ReminderDefaults.fromMap(rawReminderDefaults)
          : rawReminderDefaults is Map
              ? ReminderDefaults.fromMap(Map<String, Object?>.from(rawReminderDefaults))
              : const AppSettings.defaults().reminderDefaults,
      perPrayerReminderConfig: reminderConfigMap,
      companionLastTab: enumValue(
        CompanionSection.values,
        map['companionLastTab'],
        const AppSettings.defaults().companionLastTab,
      ),
    );
  }
}

class CityPreset {
  const CityPreset({
    required this.id,
    required this.city,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
  });

  final String id;
  final String city;
  final String region;
  final double latitude;
  final double longitude;
  final String timeZoneId;

  String get label => '$city, $region';
}

class LocationSnapshot {
  const LocationSnapshot({
    required this.label,
    required this.detail,
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
    required this.source,
    required this.timestamp,
    this.accuracyMeters,
    this.fallbackReason,
  });

  final String label;
  final String detail;
  final double latitude;
  final double longitude;
  final String timeZoneId;
  final LocationSnapshotSource source;
  final DateTime timestamp;
  final double? accuracyMeters;
  final String? fallbackReason;

  bool get usesDeviceLocation => source != LocationSnapshotSource.preset;

  String get freshnessLabel {
    final age = DateTime.now().difference(timestamp);
    if (age.inMinutes < 2) {
      return 'Just updated';
    }
    if (age.inMinutes < 60) {
      return '${age.inMinutes} min ago';
    }
    if (age.inHours < 24) {
      return '${age.inHours} h ago';
    }
    return '${age.inDays} d ago';
  }

  String get sourceLabel => source.label;
}

class PlatformReadiness {
  const PlatformReadiness({
    required this.notificationSchedulingSupported,
    required this.notificationDetail,
    required this.exactAlarmControlSupported,
    required this.exactAlarmDetail,
    required this.compassSensorSupported,
    required this.compassDetail,
    required this.nativeDesktopSupported,
    required this.nativeDesktopDetail,
  });

  const PlatformReadiness.defaults()
      : notificationSchedulingSupported = false,
        notificationDetail = 'Platform support has not been checked yet.',
        exactAlarmControlSupported = false,
        exactAlarmDetail = 'Platform support has not been checked yet.',
        compassSensorSupported = false,
        compassDetail = 'Platform support has not been checked yet.',
        nativeDesktopSupported = false,
        nativeDesktopDetail = 'Platform support has not been checked yet.';

  final bool notificationSchedulingSupported;
  final String notificationDetail;
  final bool exactAlarmControlSupported;
  final String exactAlarmDetail;
  final bool compassSensorSupported;
  final String compassDetail;
  final bool nativeDesktopSupported;
  final String nativeDesktopDetail;
}

class PrayerEntry {
  const PrayerEntry({
    required this.prayer,
    required this.label,
    required this.time,
    required this.caption,
  });

  final Prayer prayer;
  final String label;
  final DateTime time;
  final String caption;

  bool get isObligatory => prayer != Prayer.sunrise;
  String get key => prayerKey(prayer);
}

class PrayerDayPlan {
  const PrayerDayPlan({
    required this.localDate,
    required this.timeZoneId,
    required this.hijriLabel,
    required this.prayers,
  });

  final DateTime localDate;
  final String timeZoneId;
  final String hijriLabel;
  final List<PrayerEntry> prayers;

  List<PrayerEntry> get obligatoryPrayers => prayers.where((entry) => entry.isObligatory).toList();
}

class PrayerSnapshot {
  const PrayerSnapshot({
    required this.current,
    required this.next,
    required this.remaining,
  });

  final PrayerEntry current;
  final PrayerEntry next;
  final Duration remaining;
}

class QuranSearchResult {
  const QuranSearchResult({
    required this.surah,
    required this.verse,
    required this.page,
    required this.surahName,
    required this.arabic,
    required this.translation,
  });

  final int surah;
  final int verse;
  final int page;
  final String surahName;
  final String arabic;
  final String translation;
}

class DhikrEntry {
  const DhikrEntry({
    required this.category,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    required this.repetitions,
  });

  final DhikrCategory category;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;
  final int repetitions;
}

String prayerKey(Prayer prayer) {
  switch (prayer) {
    case Prayer.fajr:
      return 'fajr';
    case Prayer.sunrise:
      return 'sunrise';
    case Prayer.dhuhr:
      return 'dhuhr';
    case Prayer.asr:
      return 'asr';
    case Prayer.maghrib:
      return 'maghrib';
    case Prayer.isha:
      return 'isha';
    case Prayer.none:
      return 'none';
  }
}

String prayerLabelFromKey(String key) {
  switch (key) {
    case 'fajr':
      return 'Fajr';
    case 'dhuhr':
      return 'Dhuhr';
    case 'asr':
      return 'Asr';
    case 'maghrib':
      return 'Maghrib';
    case 'isha':
      return 'Isha';
    case 'sunrise':
      return 'Sunrise';
    default:
      return key;
  }
}

Prayer prayerFromKey(String key) {
  switch (key) {
    case 'fajr':
      return Prayer.fajr;
    case 'dhuhr':
      return Prayer.dhuhr;
    case 'asr':
      return Prayer.asr;
    case 'maghrib':
      return Prayer.maghrib;
    case 'isha':
      return Prayer.isha;
    case 'sunrise':
      return Prayer.sunrise;
    default:
      return Prayer.none;
  }
}
