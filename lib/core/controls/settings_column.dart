import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Column used by every section. Each [SettingsHeading] and [SettingsBreak]
/// starts a new card, with a line between its rows. Plain texts are shown as
/// hints, which belong to the row above them. So does a button in an [Align].
class SettingsColumn extends StatelessWidget {
  const new({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final groups = <(Widget?, List<Widget>)>[];
    bool belongsAbove(Widget child) => child is Padding || child is Align;
    for (final child in children) {
      if (child is SettingsHeading || child is SettingsBreak) {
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
              // Each control and text is a stop of its own for screen readers,
              // instead of one long text for the whole card.
              semanticContainer: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, item) in items.indexed) ...[
                      if (index > 0 && !belongsAbove(item))
                        const Divider(height: 1),
                      item,
                    ],
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Begins another card that needs no name.
class SettingsBreak extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(height: 12);
}

/// The name of a card of settings, smaller than a [SectionHeading].
class SettingsHeading extends StatelessWidget {
  const new(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
    child: Semantics(
      container: true,
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// What a control does, in the quieter colour of a subtitle.
class HintText extends StatelessWidget {
  const new(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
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
