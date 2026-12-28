import 'dart:async';

import 'package:ascend/core/format.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in `main` and in tests.
final servicesProvider = Provider<AppServices>(
  (ref) => throw StateError('servicesProvider must be overridden'),
);

/// Settings read before the first frame, so the theme never flashes.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

/// Whether the phone writes times with 24 hours. Read before the first frame
/// too, so no time changes its look.
final initialPhoneClockProvider = Provider<bool>((ref) => true);

final phoneClockProvider = NotifierProvider<PhoneClock, bool>(PhoneClock.new);

final class PhoneClock extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialPhoneClockProvider);

  /// The user may have changed it while the app was away.
  Future<void> refresh() async {
    final uses24Hours = await ref.read(servicesProvider).device.uses24Hours();
    if (ref.mounted) state = uses24Hours;
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Single path for changing settings: update, persist, re-plan.
final class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> change(AppSettings Function(AppSettings current) edit) async {
    state = edit(state);
    await ref.read(servicesProvider).settings.save(state);
    ref.read(replanProvider.notifier).request();
  }

  /// Changes the place, and the method too when entering a new country.
  Future<void> setPlace(Place place, {bool suggestMethod = false}) => change(
    (s) => s.copyWith(
      place: place,
      calculation: suggestMethod
          ? CalculationSettings.suggestedFor(place.countryCode)
          : null,
    ),
  );
}

final replanProvider = NotifierProvider<ReplanController, ReplanReport?>(
  ReplanController.new,
);

/// Whether the last attempt to plan reminders and alarms failed. What was
/// planned before that still arrives.
final planFailedProvider = NotifierProvider<PlanFailedNotifier, bool>(
  PlanFailedNotifier.new,
);

final class PlanFailedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void failed() => state = true;
  void worked() => state = false;
}

/// Runs [Replanner], merging bursts of requests into one.
final class ReplanController extends Notifier<ReplanReport?> {
  static const _debounce = Duration(milliseconds: 400);
  static const _later = Duration(seconds: 30);

  /// Long enough for the background isolate to let go of the database.
  static const _retryAfter = Duration(seconds: 2);
  Timer? _timer;

  @override
  ReplanReport? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void request() {
    _timer?.cancel();
    _timer = Timer(_debounce, () => unawaited(runNow()));
  }

  /// For changes that come one after the other for minutes, such as answers
  /// while reviewing. A request that is waiting already goes first.
  void requestLater() {
    if (_timer?.isActive ?? false) return;
    _timer = Timer(_later, () => unawaited(runNow()));
  }

  /// Null when it failed, also at the second attempt.
  Future<ReplanReport?> runNow() async {
    _timer?.cancel();
    final services = ref.read(servicesProvider);
    for (final isLast in [false, true]) {
      try {
        final report = await services.replanner.run();
        if (ref.mounted) {
          state = report;
          ref.read(planFailedProvider.notifier).worked();
        }
        return report;
      } on PlaceLost {
        // The pages ask for a place already.
        return null;
      } on Object catch (error, stack) {
        services.log.add(error, stack);
      }
      if (!isLast) await Future<void>.delayed(_retryAfter);
      if (!ref.mounted) return null;
    }
    ref.read(planFailedProvider.notifier).failed();
    return null;
  }
}

/// Ticks once a second, on the second, while something is listening.
final nowProvider = NotifierProvider.autoDispose<NowTicker, DateTime>(
  NowTicker.new,
);

/// Changes once a minute, for what needs no seconds.
final currentMinute = nowProvider.select(
  (now) => now.millisecondsSinceEpoch ~/ 60000,
);

final class NowTicker extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    ref.onDispose(() => _timer?.cancel());
    final now = ref.watch(servicesProvider).clock.nowUtc();
    _arm(now);
    return now;
  }

  void _arm(DateTime now) {
    _timer = Timer(Duration(milliseconds: 1000 - now.millisecond), () {
      final next = ref.read(servicesProvider).clock.nowUtc();
      state = next;
      _arm(next);
    });
  }
}

final prayerScheduleProvider = Provider<PrayerSchedule?>((ref) {
  final place = ref.watch(settingsProvider.select((s) => s.place));
  ref.watch(settingsProvider.select((s) => s.calculation));
  if (place == null) return null;
  return ref
      .watch(servicesProvider)
      .scheduleFor(place, ref.read(settingsProvider));
});

/// The current and next prayer. Changes only when a prayer time passes.
final prayerPositionProvider = Provider.autoDispose<PrayerPosition?>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return null;
  final now = ref.watch(nowProvider);
  return const PrayerPositionFinder().find(schedule, now).valueOrNull;
});

/// Local date at the chosen place.
final todayProvider = Provider.autoDispose<CivilDate>((ref) {
  final now = ref.watch(nowProvider);
  final schedule = ref.watch(prayerScheduleProvider);
  return schedule?.dateAt(now) ??
      ref.watch(servicesProvider).zones.dateAt(now, 'UTC');
});

/// The Hijri date in effect, which flips at Maghrib.
final hijriTodayProvider = Provider.autoDispose<HijriDate?>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return null;
  final settings = ref.watch(settingsProvider);
  return ref
      .watch(servicesProvider)
      .hijriFor(settings)
      .dateAt(
        schedule: schedule,
        now: ref.watch(nowProvider),
        adjustment: settings.hijri.dayAdjustment,
      )
      .valueOrNull;
});

/// The Hijri date shown for the daytime of a calendar cell.
final hijriOfDayProvider = Provider.autoDispose.family<HijriDate?, CivilDate>((
  ref,
  date,
) {
  final hijri = ref.watch(settingsProvider.select((s) => s.hijri));
  final settings = ref.read(settingsProvider);
  return ref
      .watch(servicesProvider)
      .hijriFor(settings)
      .forDaytimeOf(date, adjustment: hijri.dayAdjustment)
      .valueOrNull;
});

final activeAthkarProvider = Provider.autoDispose<AthkarWindow?>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return null;
  return const AthkarWindows().active(
    schedule,
    ref.watch(settingsProvider.select((s) => s.athkar)),
    ref.watch(nowProvider),
  );
});

extension FormatterContext on WidgetRef {
  Formatter formatter(BuildContext context) => Formatter(
    AppLocalizations.of(context),
    watch(settingsProvider.select((s) => s.display)),
    watch(servicesProvider).zones,
    phoneUses24Hours: watch(phoneClockProvider),
    hasJumuah: watch(settingsProvider.select((s) => s.notifications.hasJumuah)),
  );
}

extension WordsUnderArabic on WidgetRef {
  /// Whether [words] stand under the Arabic at [place]. Until the user decides
  /// all of them do, but in Arabic only the reward does.
  bool shows(BuildContext context, Words words, TextPlace place) =>
      watch(
        settingsProvider.select((s) => s.appearance.words[(words, place)]),
      ) ??
      (words == Words.reward || context.languageCode != 'ar');
}

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The app's language, as a two letter code.
  String get languageCode => Localizations.localeOf(this).languageCode;

  /// Whether Arabic names of prayers and surahs need no Latin beside them.
  bool get readsArabic => const {'ar', 'ur'}.contains(languageCode);
}
