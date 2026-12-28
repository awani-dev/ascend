import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/wheel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the alarm is measured from, and by how much.
class AlarmTimeEditor extends ConsumerStatefulWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  ConsumerState<AlarmTimeEditor> createState() => _AlarmTimeEditorState();
}

class _AlarmTimeEditorState extends ConsumerState<AlarmTimeEditor> {
  // What each kind of time was last, for whoever only wanted to look at the
  // other.
  AlarmAnchor _prayer = AlarmAnchor.all.first;
  ClockAnchor _clock = const ClockAnchor(MinuteOfDay(6 * 60));

  /// Minutes from the prayer, negative before it. Every 5 up to an hour, then
  /// in larger steps, and always what the alarm had when it was opened.
  late final List<int> _offsets = () {
    final after = [
      for (var m = 5; m < 60; m += 5) m,
      for (var m = 60; m < 180; m += 15) m,
      for (var m = 180; m <= Alarm.maxOffset; m += 30) m,
    ];
    return {
      for (final m in after) ...{-m, m},
      0,
      if (_alarm.anchor is! ClockAnchor) _alarm.baseTime,
      _alarm.offset.value * _alarm.direction.sign,
    }.toList()..sort();
  }();

  Alarm get _alarm => widget.alarm;

  void _setAnchor(AlarmAnchor anchor) {
    // Times per day are minutes from the anchor, or times on the clock. One
    // kind means nothing as the other.
    final sameKind = (anchor is ClockAnchor) == (_alarm.anchor is ClockAnchor);
    widget.onChanged(
      _alarm.copyWith(anchor: anchor, dayTimes: sameKind ? null : const {}),
    );
  }

  void _setKind({required bool isClock}) {
    switch (_alarm.anchor) {
      case final ClockAnchor clock:
        _clock = clock;
      case final prayer:
        _prayer = prayer;
    }
    _setAnchor(isClock ? _clock : _prayer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final anchor = _alarm.anchor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: _oneLine(l10n.prayerTimes)),
            ButtonSegment(value: true, label: _oneLine(l10n.clockTime)),
          ],
          selected: {anchor is ClockAnchor},
          onSelectionChanged: (value) => _setKind(isClock: value.single),
        ),
        const SizedBox(height: 12),
        FadeSwitcher(
          alignment: Alignment.topCenter,
          child: KeyedSubtree(
            key: ValueKey(anchor is ClockAnchor),
            child: anchor is ClockAnchor
                ? _ClockWheels(
                    value: anchor.minute,
                    onChanged: (minute) => _setAnchor(ClockAnchor(minute)),
                  )
                : _aroundPrayer(context),
          ),
        ),
      ],
    );
  }

  /// Large text gets smaller here before a word would break in two.
  static Widget _oneLine(String text) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text));

  Widget _aroundPrayer(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WheelBand(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Wheel(
                  name: l10n.offset,
                  count: _offsets.length,
                  chosen: _offsets.indexOf(_alarm.baseTime),
                  label: (index) => switch (_offsets[index]) {
                    0 => l10n.onTime,
                    final m when m < 0 => l10n.offsetBefore(format.minutes(-m)),
                    final m => l10n.offsetAfter(format.minutes(m)),
                  },
                  onChanged: (index) {
                    final time = _offsets[index];
                    widget.onChanged(
                      _alarm.copyWith(
                        direction: time == 0
                            ? null
                            : time < 0
                            ? AlarmDirection.before
                            : AlarmDirection.after,
                        offset: Minutes(time.abs()),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: Wheel(
                  name: l10n.anchor,
                  count: AlarmAnchor.all.length,
                  chosen: AlarmAnchor.all.indexOf(_alarm.anchor),
                  label: (index) => format.anchor(AlarmAnchor.all[index]),
                  onChanged: (index) => _setAnchor(AlarmAnchor.all[index]),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        HintText(l10n.anchorHint),
      ],
    );
  }
}

/// The hour, the minute and, on a clock of twelve hours, the half of the day.
/// A tap on what is chosen opens the time picker of the system, for those who
/// would rather type.
class _ClockWheels extends ConsumerWidget {
  const new({required this.value, required this.onChanged});

  final MinuteOfDay value;
  final ValueChanged<MinuteOfDay> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final has24Hours = format.uses24Hours;
    final MinuteOfDay(:hour, :minute) = value;
    void set(int hour, int minute) =>
        onChanged(MinuteOfDay(hour * 60 + minute));
    Future<void> type() async {
      final picked = await pickTime(context, format, value);
      if (picked != null) onChanged(picked);
    }

    String two(int n) => format.digits('$n'.padLeft(2, '0'));
    final hours = has24Hours ? 24 : 12;
    return WheelBand(
      child: Row(
        children: [
          Expanded(
            flex: 2,
            // The hour stands left of the minutes in every language.
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(
                  child: Wheel(
                    key: ValueKey(hours),
                    name: l10n.ringAt,
                    count: hours,
                    chosen: hour % hours,
                    loops: true,
                    label: (h) =>
                        has24Hours ? two(h) : format.digits(h == 0 ? 12 : h),
                    onChanged: (h) =>
                        set(has24Hours || hour < 12 ? h : h + 12, minute),
                    onTap: () => unawaited(type()),
                  ),
                ),
                Expanded(
                  child: Wheel(
                    name: l10n.minutesUnit,
                    count: 60,
                    chosen: minute,
                    loops: true,
                    label: two,
                    onChanged: (m) => set(hour, m),
                    onTap: () => unawaited(type()),
                  ),
                ),
              ],
            ),
          ),
          if (!has24Hours)
            Expanded(
              child: Wheel(
                name: l10n.ringAt,
                count: 2,
                chosen: hour ~/ 12,
                label: (half) => half == 0 ? l10n.am : l10n.pm,
                onChanged: (half) => set(hour % 12 + half * 12, minute),
              ),
            ),
        ],
      ),
    );
  }
}
