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

  /// Fasts today, but Fajr has not come yet.
  beforeFajr,

  /// From Fajr to Maghrib.
  fasting,

  /// Fasted today, and Maghrib has passed.
  completed,

  /// Eid or a day of Tashriq, when nobody fasts.
  forbidden,

  /// Maghrib has passed on a day without fasting, so there is nothing to ask.
  dayOver,

  /// Not known yet, or the user does not want to be asked.
  hidden;

  static FastingStatus resolve({
    required FastingAnswer? answer,
    required CivilDate today,
    required DateTime now,
    required DateTime fajr,
    required DateTime maghrib,
    bool isPlanned = false,
    bool isForbidden = false,
  }) {
    if (isForbidden) return now.isBefore(maghrib) ? forbidden : dayOver;
    // A planned day needs no answer. A no still wins.
    final fasting = answer?.day == today
        ? answer!.fasting
        : (isPlanned ? true : null);
    if (!now.isBefore(maghrib)) return fasting ?? false ? completed : dayOver;
    return switch (fasting) {
      null => unanswered,
      true => now.isBefore(fajr) ? beforeFajr : FastingStatus.fasting,
      false => notFasting,
    };
  }
}

/// Fasts that follow the Hijri calendar. Each rests on a narration, which the
/// page of the plan names.
enum FastDay {
  ramadan,

  /// The 13th, 14th and 15th of every month.
  whiteDays,

  /// Six days after Eid al-Fitr, planned from the 2nd to the 7th.
  shawwal,
  arafah,

  /// With the day before it.
  ashura;

  bool includes(HijriDate date) => switch (this) {
    ramadan => date.isRamadan,
    whiteDays => date.day >= 13 && date.day <= 15,
    shawwal => date.month == 10 && date.day >= 2 && date.day <= 7,
    arafah => date.month == 12 && date.day == 9,
    ashura => date.month == 1 && (date.day == 9 || date.day == 10),
  };
}

/// Days that are allowed, but not fasted for their own sake.
enum FastCaution {
  /// A Friday without the day before or after it (al-Bukhari 1985).
  loneFriday,

  /// The last day or two of Sha'ban (al-Bukhari 1914).
  beforeRamadan,
}

/// The days the user means to fast: any mix of Hijri days, days of the week,
/// every other day and single dates.
final class FastingPlan {
  const new({
    this.days = const {FastDay.ramadan},
    this.weekdays = const {},
    this.everyOtherDay,
    this.changes = const {},
  });

  factory fromJson(Map<String, Object?> json) {
    final names = (json['days']! as List<Object?>).cast<String>();
    return FastingPlan(
      days: {
        for (final name in names)
          if (name != _oldMondayThursday) FastDay.values.byName(name),
      },
      // The rest is missing in settings saved by earlier versions.
      weekdays: {
        if (names.contains(_oldMondayThursday)) ...mondayThursday,
        ...(json['weekdays'] as List<Object?>? ?? const []).cast<int>().where(
          (day) => day >= DateTime.monday && day <= DateTime.sunday,
        ),
      },
      everyOtherDay: switch (json['everyOtherDay']) {
        final String date => CivilDate.parse(date),
        _ => null,
      },
      changes: {
        for (final MapEntry(:key, :value)
            in (json['changes'] as Map<String, Object?>? ?? const {}).entries)
          CivilDate.parse(key): value! as bool,
      },
    );
  }

  static const _oldMondayThursday = 'mondayThursday';
  static const mondayThursday = {DateTime.monday, DateTime.thursday};

  final Set<FastDay> days;

  /// 1 = Monday … 7 = Sunday.
  final Set<int> weekdays;

  /// The fast of Dawud: this day, and every second day from it.
  final CivilDate? everyOtherDay;

  /// Single days that the user added, true, or left out, false.
  final Map<CivilDate, bool> changes;

  /// The two Eids and the days of Tashriq, when fasting is not allowed
  /// (al-Bukhari 1990, Muslim 1141).
  static bool isForbidden(HijriDate? hijri) =>
      switch ((hijri?.month, hijri?.day)) {
        (10, 1) || (12, 10 || 11 || 12 || 13) => true,
        _ => false,
      };

  bool includes(CivilDate date, HijriDate? hijri) =>
      !isForbidden(hijri) && (changes[date] ?? _follows(date, hijri));

  bool _follows(CivilDate date, HijriDate? hijri) {
    // Its days belong to its own fast, and to no other.
    if (hijri?.isRamadan ?? false) return days.contains(FastDay.ramadan);
    return weekdays.contains(date.weekday) ||
        (everyOtherDay != null &&
            date.differenceInDays(everyOtherDay!).isEven) ||
        (hijri != null && days.any((day) => day.includes(hijri)));
  }

  /// Fasting without end is discouraged (al-Bukhari 1977).
  bool get isEveryDay => weekdays.length == 7;

  /// Friday is not fasted by itself (al-Bukhari 1985).
  bool get hasLoneFriday =>
      weekdays.contains(DateTime.friday) &&
      !weekdays.contains(DateTime.thursday) &&
      !weekdays.contains(DateTime.saturday) &&
      everyOtherDay == null;

  /// What speaks against the single days that were added. A weekly habit is
  /// the exception the narrations make, so its days are not among them. The
  /// days stay possible: someone may be making up a missed fast.
  Set<FastCaution> cautions(CivilDate today, HijriLookup hijriOf) {
    bool isFasted(CivilDate date) => includes(date, hijriOf(date));
    return {
      for (final MapEntry(key: date, value: isAdded) in changes.entries)
        if (isAdded && date.compareTo(today) >= 0 && isFasted(date)) ...[
          if (date.weekday == DateTime.friday &&
              !isFasted(date.addDays(-1)) &&
              !isFasted(date.addDays(1)))
            FastCaution.loneFriday,
          if (hijriOf(date)?.month == 8 &&
              (hijriOf(date.addDays(2))?.isRamadan ?? false))
            FastCaution.beforeRamadan,
        ],
    };
  }

  /// Adds the single day [date], or leaves it out. Changes of days before
  /// [today] have no more use.
  FastingPlan toggled(
    CivilDate date,
    HijriDate? hijri, {
    required CivilDate today,
  }) {
    if (isForbidden(hijri)) return this;
    final wanted = !includes(date, hijri);
    return copyWith(
      changes: {
        for (final MapEntry(:key, :value) in changes.entries)
          if (key != date && key.compareTo(today) >= 0) key: value,
        if (wanted != _follows(date, hijri)) date: wanted,
      },
    );
  }

  /// The first day of the plan from [from] on, or null within a year.
  CivilDate? next(CivilDate from, HijriLookup hijriOf) {
    for (var i = 0; i <= 366; i++) {
      final date = from.addDays(i);
      if (includes(date, hijriOf(date))) return date;
    }
    return null;
  }

  FastingPlan copyWith({
    Set<FastDay>? days,
    Set<int>? weekdays,
    CivilDate? Function()? everyOtherDay,
    Map<CivilDate, bool>? changes,
  }) => FastingPlan(
    days: days ?? this.days,
    weekdays: weekdays ?? this.weekdays,
    everyOtherDay: everyOtherDay == null ? this.everyOtherDay : everyOtherDay(),
    changes: changes ?? this.changes,
  );

  Map<String, Object?> toJson() => {
    'days': [
      for (final day in FastDay.values)
        if (days.contains(day)) day.name,
    ],
    'weekdays': weekdays.toList()..sort(),
    'everyOtherDay': everyOtherDay?.toString(),
    'changes': {
      for (final MapEntry(:key, :value) in changes.entries) '$key': value,
    },
  };
}

final class FastingSettings {
  const new({
    this.askOnHome = false,
    this.plan = const FastingPlan(),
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
      // Missing before it was off by default, when it was called askOnHome.
      askOnHome: json['askDaily'] as bool? ?? false,
      plan: FastingPlan.fromJson(json),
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

  /// Whether home asks on days that are not in the plan.
  final bool askOnHome;

  /// On its days the user is taken to fast until they answer no.
  final FastingPlan plan;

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
    FastingPlan? plan,
    Minutes? Function()? suhoorReminder,
    Minutes? Function()? iftarReminder,
    bool? remindAtIftar,
    ReminderDelivery? delivery,
    ReminderVibration? vibration,
    String? soundId,
  }) => FastingSettings(
    askOnHome: askOnHome ?? this.askOnHome,
    plan: plan ?? this.plan,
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
    'askDaily': askOnHome,
    ...plan.toJson(),
    'suhoor': suhoorReminder?.value,
    'iftar': iftarReminder?.value,
    'atIftar': remindAtIftar,
    'delivery': delivery.name,
    'vibration': vibration.name,
    'sound': soundId,
  };
}

/// Decides which days are fasted. An answer always wins over the plan.
final class FastingDays {
  const new({
    required this._plan,
    required this._hijriOf,
    required this._answer,
  });

  final FastingPlan _plan;
  final HijriLookup _hijriOf;
  final FastingAnswer? _answer;

  bool isFasted(CivilDate date) {
    final hijri = _hijriOf(date);
    return _answer?.day == date
        ? _answer!.fasting && !FastingPlan.isForbidden(hijri)
        : _plan.includes(date, hijri);
  }
}
