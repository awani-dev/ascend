import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/choice_grid.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the alarm rings before its prayer, right at it, or after.
enum _Side { before, at, after }

/// What the alarm is measured from, and by how much.
class AlarmTimeEditor extends ConsumerStatefulWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  ConsumerState<AlarmTimeEditor> createState() => _AlarmTimeEditorState();
}

class _AlarmTimeEditorState extends ConsumerState<AlarmTimeEditor> {
  /// Minutes that are one tap away. The others take the buttons.
  static const _offsets = [5, 10, 15, 30, 45, 60, 120];

  // What each kind of time was last, for whoever only wanted to look at the
  // other.
  AlarmAnchor _prayer = AlarmAnchor.all.first;
  ClockAnchor _clock = const ClockAnchor(MinuteOfDay(6 * 60));
  Minutes _offset = const Minutes(30);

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

  void _setSide(_Side side) {
    if (_alarm.offset.value > 0) _offset = _alarm.offset;
    widget.onChanged(
      _alarm.copyWith(
        direction: switch (side) {
          .before => .before,
          .at => null,
          .after => .after,
        },
        offset: side == .at ? const Minutes(0) : _offset,
      ),
    );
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
            ButtonSegment(value: false, label: Text(l10n.prayerTimes)),
            ButtonSegment(value: true, label: Text(l10n.clockTime)),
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
                ? TimeTile(
                    label: l10n.ringAt,
                    value: anchor.minute,
                    onChanged: (minute) => _setAnchor(ClockAnchor(minute)),
                  )
                : _aroundPrayer(context),
          ),
        ),
      ],
    );
  }

  Widget _aroundPrayer(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final offset = _alarm.offset.value;
    final side = offset == 0
        ? _Side.at
        : _alarm.direction == .before
        ? _Side.before
        : _Side.after;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in AlarmAnchor.all)
              ChoiceChip(
                label: Text(format.anchor(option)),
                selected: _alarm.anchor == option,
                onSelected: (_) => _setAnchor(option),
              ),
          ],
        ),
        const SizedBox(height: 4),
        HintText(l10n.anchorHint),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<_Side>(
            segments: [
              ButtonSegment(value: .before, label: Text(l10n.before)),
              ButtonSegment(value: .at, label: Text(l10n.onTime)),
              ButtonSegment(value: .after, label: Text(l10n.after)),
            ],
            selected: {side},
            onSelectionChanged: (value) => _setSide(value.single),
          ),
        ),
        EaseSize(
          alignment: Alignment.topCenter,
          child: side == .at
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    StepperTile(
                      label: l10n.offset,
                      value: offset,
                      text: format.minutes(offset),
                      min: 5,
                      max: Alarm.maxOffset,
                      step: 5,
                      onChanged: _setOffset,
                    ),
                    ChoiceGrid(
                      values: _offsets,
                      chosen: {offset},
                      label: (minutes) => minutes < 60
                          ? format.digits(minutes)
                          : format.shortDuration(minutes),
                      name: format.minutes,
                      onTap: _setOffset,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  void _setOffset(int minutes) =>
      widget.onChanged(_alarm.copyWith(offset: Minutes(minutes)));
}
