import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/onboarding_permissions/presentation/onboarding_steps.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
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
                            _Step.language => LanguageStep(
                              onChanged: _setLanguage,
                            ),
                            _Step.location => const LocationStep(),
                            _Step.method => const MethodStep(),
                            _Step.alarm => const AlarmStep(),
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
                      alignment: AlignmentDirectional.centerStart,
                      child: HintText(context.l10n.locationNeeded),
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
