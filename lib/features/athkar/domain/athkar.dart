import 'package:ascend/core/arabic.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/quran/domain/quran.dart';

final class Dhikr {
  const new({
    required this.id,
    required this.arabic,
    required this.repeat,
    required this.source,
    this.sourceEnglish,
    this.translation,
    this.transliteration,
    this.virtue,
    this.virtueEnglish,
    this.virtueIsNote = false,
    this.prayers = const {},
    this.reference,
    this.verse,
  });

  final int id;
  final String arabic;
  final int repeat;
  final String source;
  final String? sourceEnglish;
  final String? translation;

  /// The sound of [arabic] in Latin letters. Only the daily athkar have it.
  final String? transliteration;

  /// What the hadith says of it. That is its reward, unless [virtueIsNote].
  final String? virtue;
  final String? virtueEnglish;
  final bool virtueIsNote;

  String? virtueIn(String language) =>
      switch (language == 'ar' ? virtue : virtueEnglish) {
        // The source writes nothing where there is none.
        '' => null,
        final text => text,
      };

  /// The prayers it is said after, or empty for all of them.
  final Set<Prayer> prayers;

  /// The hadith it is from. Null for what is from the Quran, at [verse].
  final HadithReference? reference;
  final AyahRef? verse;
}

final class AthkarCategory {
  const new({
    required this.id,
    required this.titleArabic,
    required this.titleEnglish,
    required this.count,
  });

  static const morningId = 'morning';
  static const eveningId = 'evening';

  /// Whether the athkar of [id] have a time, and home offers them then.
  static bool hasTime(String id) =>
      id == morningId || id == eveningId || id == afterPrayerId;

  /// Sets without an order of their own. After prayer and before sleep the
  /// hadiths say what comes first or last, and the book lists steps in turn.
  static const withoutOrder = {morningId, eveningId, 'ch134', 'ch135'};

  static const wakingUpId = 'ch1';
  static const afterPrayerId = 'ch25';
  static const beforeSleepId = 'ch29';

  /// Shown first.
  static const featuredIds = [afterPrayerId, beforeSleepId, wakingUpId];

  final String id;
  final String titleArabic;
  final String titleEnglish;
  final int count;
}

typedef DhikrSearchResult = ({AthkarCategory category, Dhikr dhikr});

abstract interface class AthkarRepository {
  Future<List<AthkarCategory>> categories();
  Future<List<Dhikr>> items(String categoryId);
  Future<List<DhikrSearchResult>> search(String query);

  /// Categories the user saved, in the order they were saved.
  Future<List<String>> savedCategories();
  Future<void> saveCategories(List<String> ids);

  /// Completed repetitions by dhikr id for one session.
  Future<Map<int, int>> progress(String sessionKey);
  Future<void> saveProgress(String sessionKey, int dhikrId, int count);
  Future<void> clearProgress(String sessionKey);
}

enum MorningEnd { sunrise, dhuhr, asr }

enum EveningStart { asr, maghrib }

enum EveningEnd { maghrib, isha, midnight }

final class AthkarSettings {
  const new({
    this.morningEnd = MorningEnd.dhuhr,
    this.eveningStart = EveningStart.asr,
    this.eveningEnd = EveningEnd.isha,
    this.haptics = const HapticSettings(),
    this.dailyReset = true,
    this.morningReminder,
    this.eveningReminder,
  });

  factory fromJson(Map<String, Object?> json) => AthkarSettings(
    morningEnd: MorningEnd.values.byName(json['morningEnd']! as String),
    eveningStart: EveningStart.values.byName(json['eveningStart']! as String),
    eveningEnd: EveningEnd.values.byName(json['eveningEnd']! as String),
    haptics: HapticSettings.fromJson(json['haptics']! as Map<String, Object?>),
    dailyReset: json['dailyReset']! as bool,
    morningReminder: switch (json['morningReminder']) {
      final int m => Minutes(m),
      _ => null,
    },
    eveningReminder: switch (json['eveningReminder']) {
      final int m => Minutes(m),
      _ => null,
    },
  );

  final MorningEnd morningEnd;
  final EveningStart eveningStart;
  final EveningEnd eveningEnd;
  final HapticSettings haptics;
  final bool dailyReset;

  /// Minutes after Fajr, or null when off.
  final Minutes? morningReminder;

  /// Minutes after Asr, or null when off.
  final Minutes? eveningReminder;

  AthkarSettings copyWith({
    MorningEnd? morningEnd,
    EveningStart? eveningStart,
    EveningEnd? eveningEnd,
    HapticSettings? haptics,
    bool? dailyReset,
    Minutes? Function()? morningReminder,
    Minutes? Function()? eveningReminder,
  }) {
    final start = eveningStart ?? this.eveningStart;
    var end = eveningEnd ?? this.eveningEnd;
    // A window from Maghrib to Maghrib would be empty.
    if (start == EveningStart.maghrib && end == EveningEnd.maghrib) {
      end = EveningEnd.isha;
    }
    return AthkarSettings(
      morningEnd: morningEnd ?? this.morningEnd,
      eveningStart: start,
      eveningEnd: end,
      haptics: haptics ?? this.haptics,
      dailyReset: dailyReset ?? this.dailyReset,
      morningReminder: morningReminder == null
          ? this.morningReminder
          : morningReminder(),
      eveningReminder: eveningReminder == null
          ? this.eveningReminder
          : eveningReminder(),
    );
  }

  Map<String, Object?> toJson() => {
    'morningEnd': morningEnd.name,
    'eveningStart': eveningStart.name,
    'eveningEnd': eveningEnd.name,
    'haptics': haptics.toJson(),
    'dailyReset': dailyReset,
    'morningReminder': morningReminder?.value,
    'eveningReminder': eveningReminder?.value,
  };
}

enum AthkarPeriod {
  morning(AthkarCategory.morningId),
  evening(AthkarCategory.eveningId);

  new(this.categoryId);
  final String categoryId;
}

typedef AthkarWindow = ({
  AthkarPeriod period,
  CivilDate day,
  DateTime start,
  DateTime end,
});

/// Derives from the day's prayer times when athkar are said.
final class AthkarWindows {
  const new();

  AthkarWindow morning(PrayerDay day, AthkarSettings settings) => (
    period: AthkarPeriod.morning,
    day: day.date,
    start: day[Prayer.fajr],
    end: switch (settings.morningEnd) {
      MorningEnd.sunrise => day[Prayer.sunrise],
      MorningEnd.dhuhr => day[Prayer.dhuhr],
      MorningEnd.asr => day[Prayer.asr],
    },
  );

  AthkarWindow evening(PrayerDay day, AthkarSettings settings) => (
    period: AthkarPeriod.evening,
    day: day.date,
    start: switch (settings.eveningStart) {
      EveningStart.asr => day[Prayer.asr],
      EveningStart.maghrib => day[Prayer.maghrib],
    },
    end: switch (settings.eveningEnd) {
      EveningEnd.maghrib => day[Prayer.maghrib],
      EveningEnd.isha => day[Prayer.isha],
      EveningEnd.midnight => day.midnight,
    },
  );

  /// The window containing [now], or null between windows.
  AthkarWindow? active(
    PrayerSchedule schedule,
    AthkarSettings settings,
    DateTime now,
  ) {
    for (final day in schedule.days(schedule.dateAt(now).addDays(-1), 2)) {
      for (final window in [morning(day, settings), evening(day, settings)]) {
        if (!now.isBefore(window.start) && now.isBefore(window.end)) {
          return window;
        }
      }
    }
    return null;
  }

  /// The prayer that athkar are said after at [now]. Those of Fajr stay past
  /// sunrise, for whoever prays late.
  PrayerInstant? prayerAt(PrayerSchedule schedule, DateTime now) => schedule
      .days(schedule.dateAt(now).addDays(-1), 2)
      .expand((day) => day.instants)
      .where((i) => i.prayer != Prayer.sunrise && !i.at.isAfter(now))
      .lastOrNull;

  /// Until when home offers the athkar after [prayer].
  DateTime afterPrayerEnd(PrayerInstant prayer) =>
      prayer.at.add(const Duration(hours: 1));

  /// Identifies a reading session. A new key means the counters start again.
  ///
  /// The set after prayer starts again with each prayer. Every other one
  /// starts again at Fajr, once for each Hijri date. That date
  /// changes at Maghrib, in the middle of the evening athkar, while at Fajr
  /// the evening is surely over and the next one has not been started early.
  String sessionKey(
    String categoryId,
    PrayerSchedule schedule,
    AthkarSettings settings,
    DateTime now,
  ) {
    if (!settings.dailyReset) return '$categoryId|always';
    if (categoryId == AthkarCategory.afterPrayerId) {
      if (prayerAt(schedule, now) case (:final prayer, at: _, :final day)) {
        return '$categoryId|$day.${prayer.name}';
      }
    }
    return '$categoryId|${dayAt(schedule, now)}';
  }

  /// The day whose athkar are said at [now]. It lasts from Fajr to Fajr.
  CivilDate dayAt(PrayerSchedule schedule, DateTime now) {
    final today = schedule.dateAt(now);
    final fajr = schedule.day(today).valueOrNull?[Prayer.fajr];
    final isNight = fajr != null && now.isBefore(fajr);
    return isNight ? today.addDays(-1) : today;
  }
}

/// [items] with those first that are said the quickest, repetitions included.
List<Dhikr> shortestFirst(List<Dhikr> items) {
  int length(Dhikr dhikr) => foldArabic(dhikr.arabic).length * dhikr.repeat;
  return [...items]..sort((a, b) {
    final byLength = length(a).compareTo(length(b));
    return byLength == 0 ? a.id.compareTo(b.id) : byLength;
  });
}

/// Where to go on in [items]: the first one not yet repeated often enough, or
/// the beginning when all are done.
int firstUnfinished(List<Dhikr> items, Map<int, int> progress) {
  final index = items.indexWhere((d) => (progress[d.id] ?? 0) < d.repeat);
  return index < 0 ? 0 : index;
}
