import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarm_defaults_view.dart';
import 'package:ascend/features/notifications/presentation/do_not_disturb_view.dart';
import 'package:ascend/features/notifications/presentation/home_widget_settings_view.dart';
import 'package:ascend/features/notifications/presentation/notification_detail_views.dart';
import 'package:ascend/features/notifications/presentation/notification_settings_view.dart';
import 'package:ascend/features/settings/presentation/about_settings_view.dart';
import 'package:ascend/features/settings/presentation/appearance_settings_view.dart';
import 'package:ascend/features/settings/presentation/calculation_settings_view.dart';
import 'package:ascend/features/settings/presentation/data_settings_view.dart';
import 'package:ascend/features/settings/presentation/display_settings_view.dart';
import 'package:ascend/features/settings/presentation/hijri_settings_view.dart';
import 'package:ascend/features/settings/presentation/iqama_settings_view.dart';
import 'package:ascend/features/settings/presentation/settings_section.dart';
import 'package:ascend/features/support/presentation/support_view.dart';
import 'package:material_ui/material_ui.dart';

Widget _viewOf(SettingsSection section) => switch (section) {
  .calculation => const CalculationSettingsView(),
  .iqama => const IqamaSettingsView(),
  .display => const DisplaySettingsView(),
  .appearance => const AppearanceSettingsView(),
  .notifications => const NotificationSettingsView(),
  .otherTimes => const OtherTimesView(),
  .quietHours => const QuietHoursView(),
  .countdown => const CountdownSettingsView(),
  .reminderLook => const ReminderLookView(),
  .doNotDisturb => const DoNotDisturbView(),
  .widget => const HomeWidgetSettingsView(),
  .alarms => const AlarmDefaultsView(),
  .hijri => const HijriSettingsView(),
  .data => const DataSettingsView(),
  .support => const SupportSettingsView(),
  .about => const AboutSettingsView(),
};

class SettingsSectionScreen extends StatelessWidget {
  const new({required this.section, this.view, super.key});
  final SettingsSection section;

  /// Its contents, where they open in a special way.
  final Widget? view;

  @override
  Widget build(BuildContext context) => ScrollPage(
    title: section.title(context.l10n),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        sliver: SliverToBoxAdapter(child: view ?? _viewOf(section)),
      ),
    ],
  );
}
