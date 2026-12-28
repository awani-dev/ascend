import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/fasting/presentation/fasting_settings_view.dart';
import 'package:ascend/features/notifications/presentation/do_not_disturb_view.dart';
import 'package:ascend/features/notifications/presentation/home_widget_settings_view.dart';
import 'package:ascend/features/notifications/presentation/notification_detail_views.dart';
import 'package:ascend/features/notifications/presentation/notification_settings_view.dart';
import 'package:ascend/features/settings/presentation/about_settings_view.dart';
import 'package:ascend/features/settings/presentation/alarm_defaults_view.dart';
import 'package:ascend/features/settings/presentation/appearance_settings_view.dart';
import 'package:ascend/features/settings/presentation/athkar_settings_view.dart';
import 'package:ascend/features/settings/presentation/calculation_settings_view.dart';
import 'package:ascend/features/settings/presentation/data_settings_view.dart';
import 'package:ascend/features/settings/presentation/display_settings_view.dart';
import 'package:ascend/features/settings/presentation/hijri_settings_view.dart';
import 'package:ascend/features/settings/presentation/quran_settings_view.dart';
import 'package:ascend/features/support/presentation/support_view.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum SettingsSection {
  calculation,
  display,
  appearance,
  notifications,
  otherTimes,
  quietHours,
  countdown,
  reminderLook,
  doNotDisturb,
  widget,
  alarms,
  fasting,
  athkar,
  quran,
  hijri,
  data,
  support,
  about;

  /// Where the page of this section is.
  String get path => '/section/$name';

  String title(AppLocalizations l) => switch (this) {
    calculation => l.calculation,
    display => l.display,
    appearance => l.appearance,
    notifications => l.notifications,
    otherTimes => l.otherTimes,
    quietHours => l.quietHours,
    countdown => l.persistentNotification,
    reminderLook => l.reminderLook,
    doNotDisturb => l.dnd,
    widget => l.homeWidget,
    fasting => l.fasting,
    alarms => l.navAlarms,
    athkar => l.navAthkar,
    quran => l.navQuran,
    hijri => l.hijriCalendar,
    data => l.data,
    support => l.support,
    about => l.about,
  };

  Widget get _view => switch (this) {
    calculation => const CalculationSettingsView(),
    display => const DisplaySettingsView(),
    appearance => const AppearanceSettingsView(),
    notifications => const NotificationSettingsView(),
    otherTimes => const OtherTimesView(),
    quietHours => const QuietHoursView(),
    countdown => const CountdownSettingsView(),
    reminderLook => const ReminderLookView(),
    doNotDisturb => const DoNotDisturbView(),
    widget => const HomeWidgetSettingsView(),
    fasting => const FastingSettingsView(),
    alarms => const AlarmDefaultsView(),
    athkar => const AthkarSettingsView(),
    quran => const QuranSettingsView(),
    hijri => const HijriSettingsView(),
    data => const DataSettingsView(),
    support => const SupportSettingsView(),
    about => const AboutSettingsView(),
  };
}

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
        sliver: SliverToBoxAdapter(child: view ?? section._view),
      ),
    ],
  );
}
