import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/alarms/presentation/alarm_suggestions.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Step { language, location, method, alarm, permissions }

/// First launch: language, location, method, an alarm for Fajr, permissions.
/// Works offline.
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.language;
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    // Start in the phone's language when it is one of ours.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final device = WidgetsBinding.instance.platformDispatcher.locale;
      final language = AppLanguage.fromCode(device.languageCode);
      if (mounted && ref.read(settingsProvider).display.language != language) {
        _setLanguage(language);
      }
    });
  }

  void _setLanguage(AppLanguage language) => ref.change(
    (s) => s.copyWith(display: s.display.copyWith(language: language)),
  );

  void _go(int direction) => setState(() {
    _forward = direction > 0;
    _step = _Step.values[_step.index + direction];
  });

  Future<void> _finish() async {
    final router = GoRouter.of(context);
    await ref
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(onboarded: true));
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final hasPlace = ref.watch(settingsProvider.select((s) => s.place != null));
    final canContinue = _step != _Step.location || hasPlace;
    return PopScope(
      canPop: _step == _Step.language,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(-1);
      },
      child: Scaffold(
        body: SafeArea(
          child: ReadableWidth(
            child: Column(
              children: [
                _StepBar(current: _step.index, total: _Step.values.length),
                Expanded(
                  child: SlideSwitcher(
                    forward: _forward,
                    child: SingleChildScrollView(
                      key: ValueKey(_step),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Heading(_step),
                          const SizedBox(height: 20),
                          switch (_step) {
                            _Step.language => _Languages(
                              onChanged: _setLanguage,
                            ),
                            _Step.location => const _LocationStep(),
                            _Step.method => const _MethodStep(),
                            _Step.alarm => const _AlarmStep(),
                            _Step.permissions => const PermissionList(),
                          },
                        ],
                      ),
                    ),
                  ),
                ),
                if (!canContinue)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        context.l10n.locationNeeded,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ),
                _Buttons(
                  step: _step,
                  onBack: () => _go(-1),
                  onContinue: canContinue
                      ? () => _step == _Step.permissions
                            ? unawaited(_finish())
                            : _go(1)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What a page asks for, and why.
class _Heading extends StatelessWidget {
  const new(this.step);
  final _Step step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(switch (step) {
          _Step.language => l10n.welcome,
          _Step.location => l10n.whereAreYou,
          _Step.method => l10n.howCalculated,
          _Step.alarm => l10n.wakeForFajr,
          _Step.permissions => l10n.stayOnTime,
        }, style: titleStyle(theme.textTheme.headlineLarge)),
        const SizedBox(height: 8),
        Text(switch (step) {
          _Step.language => l10n.offlinePromise,
          _Step.location => l10n.locationReason,
          _Step.method => l10n.methodReason,
          _Step.alarm => l10n.wakeForFajrReason,
          _Step.permissions => l10n.permissionsReason,
        }, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const new({
    required this.step,
    required this.onBack,
    required this.onContinue,
  });

  final _Step step;
  final VoidCallback onBack;

  /// Null while the page still needs an answer.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      // One below the other where large text needs it.
      child: OverflowBar(
        alignment: step == _Step.language
            ? MainAxisAlignment.end
            : MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.end,
        overflowDirection: VerticalDirection.up,
        children: [
          if (step != _Step.language)
            TextButton(onPressed: onBack, child: Text(l10n.back)),
          FilledButton(
            onPressed: onContinue,
            child: Text(
              step == _Step.permissions ? l10n.start : l10n.continueLabel,
            ),
          ),
        ],
      ),
    );
  }
}

/// How far through the setup the user is.
class _StepBar extends StatelessWidget {
  const new({required this.current, required this.total});
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.medium),
                height: 5,
                decoration: BoxDecoration(
                  color: i <= current
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: Corners.bar,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Languages extends ConsumerWidget {
  const new({required this.onChanged});
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phone = AppLanguage.fromCode(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: RadioGroup<AppLanguage>(
        groupValue: ref.watch(
          settingsProvider.select((s) => s.display.language),
        ),
        onChanged: (language) => onChanged(language!),
        child: Column(
          children: [
            // The phone's own language needs no search.
            for (final language in {phone, ...AppLanguage.values})
              RadioListTile(value: language, title: Text(language.nativeName)),
          ],
        ),
      ),
    );
  }
}

class _LocationStep extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(settingsProvider.select((s) => s.place));
    final language = context.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (place != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_outlined),
              title: Text(place.nameFor(language)),
              subtitle: Text(zoneLabel(context.l10n, place.zoneId)),
            ),
          ),
        LocationPicker(
          onPicked: (place) => ref
              .read(settingsProvider.notifier)
              .setPlace(place, suggestMethod: true),
        ),
      ],
    );
  }
}

/// The first of the ready-made alarms. It is off, so nothing rings that was
/// not asked for.
class _AlarmStep extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final saved = ref.watch(alarmsProvider);
    final controller = ref.read(alarmsProvider.notifier);
    final offer = fajrSuggestion(controller.draft());
    // Found again after going back, or after leaving the setup half done.
    final set = saved.value
        ?.where(
          (alarm) =>
              alarm.enabled &&
              alarm.anchor == offer.anchor &&
              alarm.offset == offer.offset,
        )
        .firstOrNull;
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    final next = controller.nextTrigger(offer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.xs,
            ),
            title: Text(format.alarmRule(offer)),
            subtitle: Text(
              [
                format.repeat(offer.repeat),
                if (next != null && zone != null) format.time(next, zone),
              ].join(' · '),
            ),
            value: set != null,
            onChanged: !saved.hasValue
                ? null
                : (on) => unawaited(
                    on ? controller.save(offer) : controller.delete(set!.id),
                  ),
          ),
        ),
        const SizedBox(height: Space.md),
        HintText(context.l10n.wakeForFajrHint),
      ],
    );
  }
}

class _MethodStep extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final calculation = ref.watch(
      settingsProvider.select((s) => s.calculation),
    );
    final schedule = ref.watch(prayerScheduleProvider);
    final day = schedule?.day(ref.watch(todayProvider)).valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceTile<PrayerMethod>(
          label: l10n.method,
          value: calculation.method,
          options: {
            // Own angles are set in the settings.
            for (final m in PrayerMethod.values)
              if (m != PrayerMethod.custom) m: format.method(m),
          },
          onChanged: (m) => ref.change(
            (s) => s.copyWith(calculation: s.calculation.copyWith(method: m)),
          ),
        ),
        ChoiceTile<AsrMadhab>(
          label: l10n.madhab,
          value: calculation.madhab,
          options: {
            AsrMadhab.shafi: l10n.madhabShafi,
            AsrMadhab.hanafi: l10n.madhabHanafi,
          },
          onChanged: (m) => ref.change(
            (s) => s.copyWith(calculation: s.calculation.copyWith(madhab: m)),
          ),
        ),
        if (day != null) ...[
          SettingsHeading(l10n.today),
          for (final prayer in Prayer.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      format.prayer(prayer, weekday: day.date.weekday),
                    ),
                  ),
                  Text(format.time(day[prayer], schedule!.place.zoneId)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
