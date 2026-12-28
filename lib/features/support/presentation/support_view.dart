import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/open_link.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/support/domain/support_ask.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _patreon = 'www.patreon.com/cw/ascendapp/membership';

void _answer(SettingsController settings) => unawaited(
  settings.change(
    (s) => s.copyWith(support: const SupportAsk(isAnswered: true)),
  ),
);

Future<void> _openPatreon(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsProvider.notifier);
  if (await openLink(context, ref, _patreon)) _answer(settings);
}

/// What a contribution is for, and what it does not do.
class SupportSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SettingsColumn(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.supportMission),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.openPatreon),
          subtitle: Text(l10n.supportHint),
          trailing: const Icon(Icons.open_in_new_outlined),
          onTap: () => unawaited(_openPatreon(context, ref)),
        ),
        Text(l10n.supportFree),
      ],
    );
  }
}

/// Asks for a contribution on the few days that [SupportAsk] allows, below
/// everything else on home, and not while something is wrong. Apple wants tips
/// to go through its own payments, so only on Android.
class SupportCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(zadDayProvider);
    final isDue = ref.watch(
      settingsProvider.select((s) => s.support.isDue(today)),
    );
    if (!isDue ||
        !ref.watch(servicesProvider).device.isAndroid ||
        deliveryProblem(context, ref) != null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.xs,
            children: [
              Text(l10n.supportThanks, style: theme.textTheme.titleMedium),
              Text(l10n.supportAsk),
              HintText(l10n.supportFree),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: Space.sm,
                children: [
                  TextButton(
                    onPressed: () {
                      _answer(ref.read(settingsProvider.notifier));
                      ScaffoldMessenger.of(context).say(l10n.supportLater);
                    },
                    child: Text(l10n.maybeLater),
                  ),
                  TextButton(
                    onPressed: () => unawaited(_openPatreon(context, ref)),
                    child: Text(l10n.openPatreon),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
