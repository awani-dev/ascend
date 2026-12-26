import 'dart:async';
import 'dart:convert';

import 'package:ascend/core/messages.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/alarm_deletion.dart';
import 'package:ascend/features/alarms/presentation/alarm_details_editor.dart';
import 'package:ascend/features/alarms/presentation/alarm_repeat_editor.dart';
import 'package:ascend/features/alarms/presentation/alarm_time_editor.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/alarms/presentation/rings_in.dart';
import 'package:ascend/features/onboarding_permissions/presentation/alarm_problem.dart';
import 'package:ascend/features/onboarding_permissions/presentation/device_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How the user left the editor: with a button, and what to say then.
typedef _Finished = ({String? message});

/// Edits [alarm]. Closing the sheet without saving is easily done by mistake,
/// so whatever was changed can be taken up again, as [edited].
Future<void> showAlarmEditor(
  BuildContext context,
  Alarm alarm, {
  Alarm? edited,
}) async {
  var draft = edited ?? alarm;
  final finished = await showSheet<_Finished>(
    context,
    (_) =>
        _AlarmEditor(alarm, edited: draft, onChanged: (value) => draft = value),
    // The tabs only distract from it here.
    isOverTabs: true,
  );
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  if (finished != null) {
    if (finished.message case final message?) messenger.say(message);
    return;
  }
  if (jsonEncode(draft.toJson()) == jsonEncode(alarm.toJson())) return;
  messenger.say(
    context.l10n.notSaved,
    action: (
      label: context.l10n.keepEditing,
      onTap: () {
        // The alarm may be gone from the page by then.
        if (!context.mounted) return;
        unawaited(showAlarmEditor(context, alarm, edited: draft));
      },
    ),
  );
}

class _AlarmEditor extends ConsumerStatefulWidget {
  const new(this.initial, {required this.edited, required this.onChanged});

  /// The alarm as it is saved.
  final Alarm initial;
  final Alarm edited;
  final ValueChanged<Alarm> onChanged;

  @override
  ConsumerState<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends ConsumerState<_AlarmEditor> {
  late Alarm _alarm = widget.edited;
  bool _isSaving = false;

  // Saving does not change the title while the sheet closes.
  late final bool _isNew = !_isSaved(ref.read(alarmsProvider).value);

  bool _isSaved(List<Alarm>? alarms) =>
      alarms?.any((alarm) => alarm.id == widget.initial.id) ?? false;

  void _set(Alarm alarm) {
    setState(() => _alarm = alarm);
    widget.onChanged(alarm);
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await _saveAndClose();
    } on Object {
      // The sheet is still open, so it can be tried again.
      if (mounted) setState(() => _isSaving = false);
      rethrow;
    }
  }

  Future<void> _saveAndClose() async {
    final controller = ref.read(alarmsProvider.notifier);
    final sheet = ModalRoute.of(context);
    final format = ref.formatter(context);
    final AppServices(:device, :clock) = ref.read(servicesProvider);
    final alarm = _alarm.copyWith(label: _alarm.label.trim(), enabled: true);
    await controller.save(alarm);
    // Asked here, where the reason is obvious.
    final isAllowed = await device.requestNotifications();
    await device.requestAlarms();
    final status = await device.status();
    if (!mounted) return;
    // The page behind the sheet says more about what is in the way.
    ref.invalidate(deviceStatusProvider);
    final problem = alarmProblem(
      format.l10n,
      status,
      isAndroid: device.isAndroid,
    );
    final next = controller.nextTrigger(alarm);
    sheet?.closeIfOpen((
      message: !isAllowed
          ? format.l10n.notificationsBlocked
          : next == null
          ? problem?.title
          : [
              ringsInText(format, next, clock.nowUtc()),
              ?problem?.title,
            ].join('\n'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = ref.watch(prayerScheduleProvider);
    final next = ref.read(alarmsProvider.notifier).nextTrigger(_alarm);
    // Without a place nothing can be calculated yet, but it can be saved.
    final neverRings = schedule != null && next == null;
    final isSaved = _isSaved(ref.watch(alarmsProvider).value);
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 14;
    final header = _Header(isNew: _isNew, next: next, neverRings: neverRings);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The ring time and Save stay in view while the options scroll. With
          // very large text they would leave no room, so only Save stays.
          if (!isLarge) header,
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (isLarge) header,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: Column(
                      spacing: 12,
                      children: [
                        _Section(
                          title: l10n.anchor,
                          child: AlarmTimeEditor(
                            alarm: _alarm,
                            onChanged: _set,
                          ),
                        ),
                        _Section(
                          title: l10n.repeat,
                          child: AlarmRepeatEditor(
                            alarm: _alarm,
                            onChanged: _set,
                          ),
                        ),
                        _Section(
                          child: AlarmDetailsEditor(
                            alarm: _alarm,
                            onChanged: _set,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                if (isSaved) ...[
                  IconButton.outlined(
                    tooltip: l10n.deleteAlarm,
                    onPressed: () {
                      deleteAlarm(
                        context,
                        ref.read(alarmsProvider.notifier),
                        widget.initial,
                      );
                      Navigator.of(context).pop<_Finished>((message: null));
                    },
                    icon: const Icon(Icons.delete_outlined),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: neverRings || _isSaving
                        ? null
                        : () => unawaited(_save()),
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the sheet is for, the way out of it, and the next ring.
class _Header extends StatelessWidget {
  const new({
    required this.isNew,
    required this.next,
    required this.neverRings,
  });

  final bool isNew;
  final DateTime? next;
  final bool neverRings;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: SectionHeading(
                isNew ? context.l10n.newAlarm : context.l10n.editAlarm,
              ),
            ),
            IconButton(
              tooltip: context.l10n.close,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_outlined),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: _NextRing(next, neverRings: neverRings),
      ),
    ],
  );
}

/// When the alarm rings next, as large as on the clock.
class _NextRing extends ConsumerWidget {
  const new(this.next, {required this.neverRings});

  final DateTime? next;
  final bool neverRings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final schedule = ref.watch(prayerScheduleProvider);
    final color = colors.onPrimaryContainer;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        // Room for three lines, so that a longer text does not move the page.
        child: Container(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
            minHeight: 60,
          ),
          alignment: AlignmentDirectional.centerStart,
          child: switch ((next, schedule)) {
            (final next?, final schedule?) => () {
              final date = format.shortDate(schedule.dateAt(next));
              final time = format.time(next, schedule.place.zoneId);
              final clock = Semantics(
                liveRegion: true,
                label: l10n.nextRings(date, time),
                excludeSemantics: true,
                child: Text(
                  time,
                  style: titleStyle(text.displaySmall)?.copyWith(color: color),
                ),
              );
              final day = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      date,
                      style: text.titleSmall?.copyWith(color: color),
                    ),
                  ),
                  RingsIn(next, style: text.bodyMedium?.copyWith(color: color)),
                ],
              );
              return MediaQuery.textScalerOf(context).scale(10) > 14
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [clock, day],
                    )
                  : Row(
                      spacing: 16,
                      children: [
                        Flexible(
                          flex: 4,
                          child: FittedBox(fit: BoxFit.scaleDown, child: clock),
                        ),
                        Expanded(flex: 5, child: day),
                      ],
                    );
            }(),
            _ => Semantics(
              liveRegion: true,
              child: Text(
                neverRings ? l10n.noUpcoming : l10n.noNextRing,
                style: text.titleMedium?.copyWith(color: color),
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// Choices that belong together.
class _Section extends StatelessWidget {
  const new({required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title case final title?) ...[
            Semantics(
              header: true,
              child: Text(
                title,
                style: titleStyle(Theme.of(context).textTheme.titleMedium),
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    ),
  );
}
