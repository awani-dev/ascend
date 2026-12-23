/// The six daily times shown to the user, in order.
enum Prayer {
  fajr,
  sunrise(isObligatory: false),
  dhuhr,
  asr,
  maghrib,
  isha;

  new({this.isObligatory = true});

  /// Sunrise ends Fajr's window; it is not itself a prayer.
  final bool isObligatory;

  static final List<Prayer> obligatory = List.unmodifiable(
    values.where((p) => p.isObligatory),
  );
}

/// Times that are not one of the five prayers but can have a reminder.
enum ExtraTime { sunrise, duha, midnight, lastThird }
