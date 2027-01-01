import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/presentation/iqama_tile.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The timetable of the user's mosque: the iqama of each prayer, and Friday.
class IqamaSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final hasJumuah = ref.watch(
      settingsProvider.select((s) => s.notifications.hasJumuah),
    );
    return SettingsColumn(
      children: [
        Text(l10n.iqamaHint),
        for (final prayer in Prayer.obligatory)
          IqamaTile(prayer, label: format.prayer(prayer)),
        SettingsHeading(l10n.jumuah),
        SettingSwitch(
          title: l10n.hasJumuah,
          subtitle: l10n.hasJumuahHint,
          value: hasJumuah,
          onChanged: (v) => ref.change(
            (s) => s.copyWith(
              notifications: s.notifications.copyWith(hasJumuah: v),
            ),
          ),
        ),
        if (hasJumuah) const SermonTile(),
      ],
    );
  }
}
