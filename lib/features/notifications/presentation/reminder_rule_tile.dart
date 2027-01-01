import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// When a reminder arrives, in one row that leads to its page.
class ReminderRuleTile extends ConsumerWidget {
  const new(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final subject = reminderSubject(name, settings, format);
    final prayer = name == jumuahName ? null : subject.prayer;
    return SettingRow(
      label: subject.title,
      value: subject.isOwn
          ? reminderSummary(
              subject,
              format,
              hasIqama:
                  name == allPrayers ||
                  prayer != null && settings.hasIqama(prayer),
            )
          : context.l10n.usesRuleOf(subject.follows!),
      opensPage: true,
      onTap: () => unawaited(context.push('/prayer/$name')),
    );
  }
}
