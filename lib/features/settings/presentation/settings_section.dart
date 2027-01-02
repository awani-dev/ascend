import 'package:ascend/l10n/gen/app_localizations.dart';

/// The pages of settings, apart from what is on them.
enum SettingsSection {
  calculation,
  iqama,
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
  hijri,
  data,
  support,
  about;

  /// Where the page of this section is.
  String get path => '/section/$name';

  String title(AppLocalizations l) => switch (this) {
    calculation => l.calculation,
    iqama => '${l.iqama} · ${l.jumuah}',
    display => l.display,
    appearance => l.appearance,
    notifications => l.notifications,
    otherTimes => l.otherTimes,
    quietHours => l.quietHours,
    countdown => l.persistentNotification,
    reminderLook => l.reminderLook,
    doNotDisturb => l.dnd,
    widget => l.homeWidget,
    alarms => l.alarmSettings,
    hijri => l.hijriCalendar,
    data => l.data,
    support => l.support,
    about => l.about,
  };
}
