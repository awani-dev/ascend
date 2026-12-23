import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';

/// The user's latest answer to "are you fasting?", for one day only.
typedef FastingAnswer = ({CivilDate day, bool fasting});

/// Keeps the latest answer. There is no history: an old answer has no use.
abstract interface class FastingRepository {
  Future<FastingAnswer?> latest();
  Future<void> save(FastingAnswer answer);
}

enum FastingStatus {
  /// Not answered yet today.
  unanswered,
  notFasting,
  fasting,

  /// Fasted today, and Maghrib has passed.
  completed,

  /// Maghrib has passed on a day without fasting, so there is nothing to ask.
  hidden;

  static FastingStatus resolve({
    required FastingAnswer? answer,
    required CivilDate today,
    required DateTime now,
    required DateTime maghrib,
  }) {
    final fasting = answer?.day == today ? answer!.fasting : null;
    if (!now.isBefore(maghrib)) return fasting ?? false ? completed : hidden;
    return switch (fasting) {
      null => unanswered,
      true => FastingStatus.fasting,
      false => notFasting,
    };
  }
}

/// Days people commonly fast.
enum FastDay {
  ramadan,
  mondayThursday,
  whiteDays;

  bool includes(CivilDate date, HijriDate? hijri) => switch (this) {
    ramadan => hijri?.month == 9,
    mondayThursday =>
      date.weekday == DateTime.monday || date.weekday == DateTime.thursday,
    whiteDays => hijri != null && hijri.day >= 13 && hijri.day <= 15,
  };
}

final class FastingSettings {
  const new({
    this.askOnHome = true,
    this.days = const {FastDay.ramadan},
    this.suhoorReminder = const Minutes(45),
    this.iftarReminder = const Minutes(15),
    this.remindAtIftar = true,
    this.delivery = ReminderDelivery.standard,
    this.vibration = ReminderVibration.normal,
    this.soundId = 'chime',
  });

  factory fromJson(Map<String, Object?> json) {
    Minutes? minutes(String key) => switch (json[key]) {
      final int m => Minutes(m.clamp(minReminder, maxReminder)),
      _ => null,
    };
    return FastingSettings(
      askOnHome: json['askOnHome']! as bool,
      days: {
        for (final name in json['days']! as List<Object?>)
          FastDay.values.byName(name! as String),
      },
      suhoorReminder: minutes('suhoor'),
      iftarReminder: minutes('iftar'),
      remindAtIftar: json['atIftar']! as bool,
      // Missing in settings saved by earlier versions.
      delivery: ReminderDelivery.values.byName(
        json['delivery'] as String? ?? 'standard',
      ),
      vibration: ReminderVibration.values.byName(
        json['vibration'] as String? ?? 'normal',
      ),
      soundId: json['sound']! as String,
    );
  }

  static const minReminder = 5;
  static const maxReminder = 180;

  final bool askOnHome;

  /// Days the user usually fasts. They decide when suhoor reminders come.
  final Set<FastDay> days;

  /// Minutes before Fajr, or null when off.
  final Minutes? suhoorReminder;

  /// Minutes before Maghrib, or null when off.
  final Minutes? iftarReminder;
  final bool remindAtIftar;
  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;

  FastingSettings copyWith({
    bool? askOnHome,
    Set<FastDay>? days,
    Minutes? Function()? suhoorReminder,
    Minutes? Function()? iftarReminder,
    bool? remindAtIftar,
    ReminderDelivery? delivery,
    ReminderVibration? vibration,
    String? soundId,
  }) => FastingSettings(
    askOnHome: askOnHome ?? this.askOnHome,
    days: days ?? this.days,
    suhoorReminder: suhoorReminder == null
        ? this.suhoorReminder
        : suhoorReminder(),
    iftarReminder: iftarReminder == null ? this.iftarReminder : iftarReminder(),
    remindAtIftar: remindAtIftar ?? this.remindAtIftar,
    delivery: delivery ?? this.delivery,
    vibration: vibration ?? this.vibration,
    soundId: soundId ?? this.soundId,
  );

  Map<String, Object?> toJson() => {
    'askOnHome': askOnHome,
    'days': [
      for (final day in FastDay.values)
        if (days.contains(day)) day.name,
    ],
    'suhoor': suhoorReminder?.value,
    'iftar': iftarReminder?.value,
    'atIftar': remindAtIftar,
    'delivery': delivery.name,
    'vibration': vibration.name,
    'sound': soundId,
  };
}

/// Decides which days get fasting reminders. An answer always wins.
final class FastingDays {
  const new({
    required this._days,
    required this._hijriOf,
    required this._answer,
  });

  final Set<FastDay> _days;
  final HijriDate? Function(CivilDate date) _hijriOf;
  final FastingAnswer? _answer;

  bool? _answered(CivilDate date) =>
      _answer?.day == date ? _answer!.fasting : null;

  /// Eid and the days of Tashriq, when fasting is not allowed.
  static bool _isForbidden(HijriDate? hijri) =>
      switch ((hijri?.month, hijri?.day)) {
        (10, 1) || (12, 10 || 11 || 12 || 13) => true,
        _ => false,
      };

  /// Whether to wake the user for suhoor.
  bool expects(CivilDate date) {
    if (_answered(date) case final answer?) return answer;
    final hijri = _hijriOf(date);
    return !_isForbidden(hijri) && _days.any((d) => d.includes(date, hijri));
  }

  /// Whether to announce iftar. Only Ramadan is assumed without an answer.
  bool isFasted(CivilDate date) =>
      _answered(date) ??
      (_days.contains(FastDay.ramadan) && _hijriOf(date)?.month == 9);
}
