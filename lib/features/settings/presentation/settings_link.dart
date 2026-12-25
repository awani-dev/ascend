import 'dart:async';

import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A row that leads to a page of settings and says what is chosen there now.
class SettingsLink extends StatelessWidget {
  const new({
    required this.title,
    required this.section,
    this.value,
    super.key,
  });

  final String title;
  final String? value;
  final SettingsSection section;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: value == null ? null : Text(value!),
    trailing: const Icon(Icons.chevron_right_outlined),
    onTap: () => unawaited(context.push('/section/${section.name}')),
  );
}
