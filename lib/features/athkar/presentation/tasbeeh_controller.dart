import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/presentation/athkar_day.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final tasbeehProvider =
    AsyncNotifierProvider.autoDispose<TasbeehController, TasbeehCounts>(
      TasbeehController.new,
    );

final class TasbeehController extends AsyncNotifier<TasbeehCounts> {
  TasbeehRepository get _repository => ref.read(servicesProvider).tasbeeh;

  @override
  Future<TasbeehCounts> build() async {
    final today = ref.watch(athkarDayProvider);
    final stored = await _repository.load();
    return stored?.on(today) ?? TasbeehCounts(day: today);
  }

  void _change(TasbeehCounts Function(TasbeehCounts) edit) {
    final current = state.value;
    // Taps before the stored counts are read would overwrite them.
    if (current == null) return;
    final next = edit(current);
    state = AsyncData(next);
    unawaited(_repository.save(next));
  }

  Haptics get _haptics => ref.read(hapticsProvider);

  /// Counts one. A stronger pulse marks the end of a phrase or a round, so
  /// there is no need to look.
  void tap(Tasbeeh item) {
    final counts = state.value;
    if (counts == null) return;
    final cue = counts.cueAfter(item);
    _haptics.play(cue);
    _change((counts) => counts.withCount(item, counts.of(item) + 1));
    if (cue == HapticCue.complete) {
      unawaited(ref.read(zadDaysProvider.notifier).finishDhikr());
    }
  }

  /// Takes over a count made in the morning athkar.
  void share(Tasbeeh item, int count) =>
      _change((counts) => counts.withShared(item, count));

  void undo(Tasbeeh item) {
    _haptics.play(HapticCue.change);
    _change((counts) => counts.withCount(item, counts.of(item) - 1));
  }

  void reset(Tasbeeh item) => restore(item, 0);

  /// Puts back a count that was cleared.
  void restore(Tasbeeh item, int count) {
    _haptics.play(HapticCue.change);
    _change((counts) => counts.withCount(item, count));
  }

  /// Switches to [item], which is then the one to go on with.
  void select(Tasbeeh item) {
    _haptics.play(HapticCue.change);
    _change((counts) => counts.withLast(item));
  }

  void setGoal(Tasbeeh item, int? goal) =>
      _change((counts) => counts.withGoal(item, goal));
}

/// The counter goes on with the dhikr that was used last.
void openCounter(BuildContext context, TasbeehCounts? counts) {
  final last = counts?.current;
  unawaited(context.push(last == null ? '/tasbeeh' : '/tasbeeh/${last.id}'));
}

String? tasbeehHeading(BuildContext context, Tasbeeh item) =>
    switch (item.kind) {
      TasbeehKind.afterPrayer => context.l10n.afterPrayer,
      TasbeehKind.beforeSleep => context.l10n.beforeSleep,
      TasbeehKind.single => null,
    };

/// What to call [item] where there is little room.
String tasbeehName(BuildContext context, Tasbeeh item) =>
    tasbeehHeading(context, item) ?? item.name!.of(context.languageCode);

const arabicSeparator = '، ';
