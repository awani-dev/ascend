import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Column used by every section. Each [SettingsHeading] starts a new card,
/// and plain texts are shown as hints.
class SettingsColumn extends StatelessWidget {
  const new({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final groups = <(SettingsHeading?, List<Widget>)>[];
    for (final child in children) {
      if (child is SettingsHeading) {
        groups.add((child, []));
        continue;
      }
      if (groups.isEmpty) groups.add((null, []));
      groups.last.$2.add(
        child is Text
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: DefaultTextStyle.merge(style: hint, child: child),
              )
            : child,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (heading, items) in groups) ...[
          ?heading,
          if (items.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class SettingsHeading extends StatelessWidget {
  const new(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class SettingSwitch extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    value: value,
    onChanged: onChanged,
  );
}

extension ChangeSettings on WidgetRef {
  void change(AppSettings Function(AppSettings s) edit) =>
      unawaited(read(settingsProvider.notifier).change(edit));
}
