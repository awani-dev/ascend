import 'dart:async';
import 'dart:math';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The day whose athkar are said now. It begins at Fajr.
final athkarDayProvider = Provider.autoDispose<CivilDate>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return ref.watch(todayProvider);
  return const AthkarWindows().dayAt(schedule, ref.watch(nowProvider));
});

/// The prayer that athkar are said after now.
final _athkarPrayerProvider = Provider.autoDispose<PrayerInstant?>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return null;
  return const AthkarWindows().prayerAt(schedule, ref.watch(nowProvider));
});

/// The athkar of a set. The set after prayer has those of the last prayer, or
/// all of them while the prayer times are unknown.
final athkarItemsProvider = FutureProvider.autoDispose
    .family<List<Dhikr>, String>((ref, id) async {
      final prayer = id == AthkarCategory.afterPrayerId
          ? ref.watch(_athkarPrayerProvider)?.prayer
          : null;
      final items = await ref.watch(servicesProvider).athkar.items(id);
      if (AthkarCategory.withoutOrder.contains(id)) return shortestFirst(items);
      if (prayer == null) return items;
      return [
        for (final dhikr in items)
          if (dhikr.prayers.isEmpty || dhikr.prayers.contains(prayer)) dhikr,
      ];
    });

/// Key of the running session. It changes when the counts start again.
final athkarSessionKeyProvider = Provider.autoDispose.family<String, String>((
  ref,
  categoryId,
) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return '$categoryId|${ref.watch(todayProvider)}';
  return const AthkarWindows().sessionKey(
    categoryId,
    schedule,
    ref.watch(settingsProvider.select((s) => s.athkar)),
    ref.watch(nowProvider),
  );
});

/// Whether every dhikr of a set was said in the running session. Never for sets
/// whose counts are kept, because they would stay said for good.
final isAthkarSaidProvider = Provider.autoDispose.family<bool, String>((
  ref,
  categoryId,
) {
  if (!ref.watch(settingsProvider.select((s) => s.athkar.dailyReset))) {
    return false;
  }
  final items = ref.watch(athkarItemsProvider(categoryId)).value;
  final session = ref.watch(athkarSessionKeyProvider(categoryId));
  final counts = ref.watch(athkarProgressProvider(session)).value;
  return items != null && counts != null && areAthkarSaid(items, counts);
});

/// The set whose time it is and when that ends, until it is said. The one after
/// prayer goes first, because its time is the shorter one.
final dueAthkarProvider =
    Provider.autoDispose<({String categoryId, DateTime end})?>((ref) {
      final due = [
        if (ref.watch(_athkarPrayerProvider) case final prayer?)
          (
            categoryId: AthkarCategory.afterPrayerId,
            end: const AthkarWindows().afterPrayerEnd(prayer),
          ),
        if (ref.watch(activeAthkarProvider) case final active?)
          (categoryId: active.period.categoryId, end: active.end),
      ];
      final now = ref.watch(nowProvider);
      for (final set in due) {
        if (now.isBefore(set.end) &&
            !ref.watch(isAthkarSaidProvider(set.categoryId))) {
          return set;
        }
      }
      return null;
    });

bool areAthkarSaid(List<Dhikr> items, Map<int, int> counts) =>
    items.isNotEmpty && items.every((d) => (counts[d.id] ?? 0) >= d.repeat);

final athkarProgressProvider = AsyncNotifierProvider.autoDispose
    .family<AthkarProgressController, Map<int, int>, String>(
      AthkarProgressController.new,
    );

final class AthkarProgressController extends AsyncNotifier<Map<int, int>> {
  new(this.sessionKey);
  final String sessionKey;

  /// Counters that hold the count of a dhikr of this set, by its id.
  Map<int, Tasbeeh> _shared = const {};

  AthkarRepository get _repository => ref.read(servicesProvider).athkar;

  @override
  Future<Map<int, int>> build() async {
    // Counters begin anew each day. A set that never does cannot share theirs.
    final [category, day] = sessionKey.split('|');
    final shares = category == AthkarCategory.morningId && day != 'always';
    final items = shares
        ? ref.watch(athkarItemsProvider(category).future)
        : null;
    final counting = shares ? ref.watch(tasbeehProvider.future) : null;
    final own = await _repository.progress(sessionKey);
    final shared = sharedCounters(await items ?? const []);
    final counts = await counting;
    _shared = shared;
    return {
      ...own,
      if (counts != null)
        for (final MapEntry(key: id, value: item) in shared.entries)
          id: min(item.narratedTotal!, max(own[id] ?? 0, counts.of(item))),
    };
  }

  /// Counts one repetition. Returns the new count.
  int count(Dhikr dhikr) => _set(dhikr, _countOf(dhikr) + 1);

  /// Whether there is a repetition to take back. A counter that went on past
  /// this set would lose what was counted there.
  bool canUndo(Dhikr dhikr) {
    if (_countOf(dhikr) == 0) return false;
    final item = _shared[dhikr.id];
    final counts = ref.read(tasbeehProvider).value;
    return item == null || counts == null || counts.of(item) <= dhikr.repeat;
  }

  void undo(Dhikr dhikr) => _set(dhikr, _countOf(dhikr) - 1);

  int _countOf(Dhikr dhikr) => state.value?[dhikr.id] ?? 0;

  int _set(Dhikr dhikr, int count) {
    final next = count.clamp(0, dhikr.repeat);
    state = AsyncData({...?state.value, dhikr.id: next});
    if (_shared[dhikr.id] case final item?) {
      ref.read(tasbeehProvider.notifier).share(item, next);
    } else {
      unawaited(_repository.saveProgress(sessionKey, dhikr.id, next));
    }
    return next;
  }

  Future<void> reset() async {
    await _repository.clearProgress(sessionKey);
    for (final item in _shared.values) {
      ref.read(tasbeehProvider.notifier).share(item, 0);
    }
    state = const AsyncData({});
  }
}

final athkarCategoriesProvider = FutureProvider<List<AthkarCategory>>(
  (ref) => ref.watch(servicesProvider).athkar.categories(),
);

final athkarSearchProvider = FutureProvider.autoDispose
    .family<List<DhikrSearchResult>, String>(
      (ref, query) => ref.watch(servicesProvider).athkar.search(query),
    );

/// The categories the user saved, as ids.
final savedAthkarProvider = AsyncNotifierProvider<SavedAthkar, List<String>>(
  SavedAthkar.new,
);

final class SavedAthkar extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() =>
      ref.watch(servicesProvider).athkar.savedCategories();

  Future<void> toggle(String id) async {
    final ids = await future;
    final next = ids.contains(id)
        ? [
            for (final other in ids)
              if (other != id) other,
          ]
        : [...ids, id];
    state = AsyncData(next);
    await ref.read(servicesProvider).athkar.saveCategories(next);
  }
}

extension AthkarCategoryTitle on AthkarCategory {
  /// The chapters of every day have a name in each language. The others keep
  /// those of their source, which has Arabic and English.
  String title(BuildContext context) => switch (context.languageCode) {
    'ar' => titleArabic,
    'en' => titleEnglish,
    _ => switch (id) {
      AthkarCategory.morningId => context.l10n.morningAthkar,
      AthkarCategory.eveningId => context.l10n.eveningAthkar,
      AthkarCategory.afterPrayerId => context.l10n.afterPrayerAthkar,
      AthkarCategory.beforeSleepId => context.l10n.beforeSleep,
      _ => titleEnglish,
    },
  };
}
