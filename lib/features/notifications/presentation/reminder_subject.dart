import 'package:ascend/core/format.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';

/// What has reminders, by the name in the address of its page: `all`, a prayer,
/// `jumuah`, or `at-` and another time.
typedef ReminderSubject = ({
  String title,

  /// The prayer, which is Dhuhr for Jumu'ah, or the other time.
  Prayer? prayer,
  ExtraTime? extra,
  ReminderRule rule,

  /// What it follows until it has a rule of its own.
  String? follows,
  bool isOwn,

  /// Null goes back to what it follows.
  NotificationSettings Function(ReminderRule?) change,
});

const allPrayers = 'all';
const jumuahName = 'jumuah';

List<String> get reminderSubjectNames => [
  allPrayers,
  for (final prayer in Prayer.obligatory) prayer.name,
  jumuahName,
  for (final time in ExtraTime.values) extraSubjectName(time),
];

String extraSubjectName(ExtraTime time) => 'at-${time.name}';

ReminderSubject reminderSubject(
  String name,
  NotificationSettings settings,
  Formatter format,
) {
  if (name == jumuahName) {
    return (
      title: format.l10n.jumuah,
      prayer: Prayer.dhuhr,
      extra: null,
      rule: settings.jumuahRule ?? settings.ruleFor(Prayer.dhuhr),
      follows: format.prayer(Prayer.dhuhr),
      isOwn: settings.jumuahRule != null,
      change: (rule) => settings.copyWith(jumuahRule: () => rule),
    );
  }
  if (Prayer.values.asNameMap()[name] case final prayer?) {
    return (
      title: format.prayer(prayer),
      prayer: prayer,
      extra: null,
      rule: settings.ruleFor(prayer),
      follows: format.l10n.defaultForAll,
      isOwn: settings.overrides.containsKey(prayer),
      change: (rule) => settings.copyWith(
        overrides: {
          for (final e in settings.overrides.entries)
            if (e.key != prayer) e.key: e.value,
          prayer: ?rule,
        },
      ),
    );
  }
  for (final time in ExtraTime.values) {
    if (name == extraSubjectName(time)) {
      return (
        title: format.extra(time),
        prayer: null,
        extra: time,
        rule: settings.extraRule(time),
        follows: null,
        isOwn: true,
        change: (rule) =>
            settings.copyWith(extras: {...settings.extras, time: ?rule}),
      );
    }
  }
  return (
    title: format.l10n.defaultForAll,
    prayer: null,
    extra: null,
    rule: settings.defaults,
    follows: null,
    isOwn: true,
    change: (rule) => settings.copyWith(defaults: rule),
  );
}

/// When the reminders of [subject] arrive, in a few words.
String reminderSummary(
  ReminderSubject subject,
  Formatter format, {
  required bool hasIqama,
}) {
  final l10n = format.l10n;
  final rule = subject.rule;
  String minutes(int count) => format.digits(l10n.minutesShort(count));
  final parts = [
    if (rule.enabled) ...[
      for (final m in rule.before.toList()..sort((a, b) => b - a))
        l10n.offsetBefore(minutes(m)),
      if (rule.atTime)
        if (subject.extra == null) l10n.atTime else subject.title,
      for (final m in rule.after.toList()..sort()) l10n.offsetAfter(minutes(m)),
      if (hasIqama)
        for (final m in rule.beforeIqama.toList()..sort((a, b) => b - a))
          l10n.beforeTime(minutes(m), l10n.iqama),
    ],
  ];
  return parts.isEmpty ? l10n.off : parts.join(' · ');
}
