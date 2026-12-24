import 'package:ascend/features/quran/domain/quran.dart';

/// One way through the Quran from verse to verse, with its own place. There
/// can be several, such as one for the whole Quran and one for memorizing.
final class Reading {
  const new({
    required this.id,
    this.name = '',
    this.start = (surah: 1, ayah: 1),
    this.last,
    this.round = 1,
  });

  /// Throws a [FormatException] or a [TypeError] when [json] is not a reading.
  factory fromJson(int id, Map<String, Object?> json) => Reading(
    id: id,
    name: json['name']! as String,
    start: _parse(json['start']! as String),
    last: switch (json['last']) {
      final String last => _parse(last),
      _ => null,
    },
    round: json['round']! as int,
  );

  /// What was kept before there were several readings.
  factory fromSinglePlace({String? last, String? round}) => Reading(
    id: 1,
    last: last == null ? null : _parse(last),
    round: round == null ? 1 : int.parse(round),
  );

  final int id;

  /// Empty for the first one, until the user names it.
  final String name;
  final AyahRef start;

  /// The last verse read, or null before the first.
  final AyahRef? last;

  /// Which reading of the whole Quran this is, from 1.
  final int round;

  AyahRef get place => last ?? start;

  Reading copyWith({String? name, AyahRef? start, AyahRef? last, int? round}) =>
      Reading(
        id: id,
        name: name ?? this.name,
        start: start ?? this.start,
        last: last ?? this.last,
        round: round ?? this.round,
      );

  Map<String, Object?> toJson() => {
    'name': name,
    'start': '${start.surah}:${start.ayah}',
    if (last case final last?) 'last': '${last.surah}:${last.ayah}',
    'round': round,
  };

  static AyahRef _parse(String text) {
    final parts = text.split(':').map(int.parse).toList();
    if (parts case [>= 1 && <= 114 && final surah, >= 1 && final ayah]) {
      return (surah: surah, ayah: ayah);
    }
    throw FormatException('Not a verse', text);
  }
}

/// Every reading, and the one that was used last. There is always one.
final class Readings {
  new(List<Reading> all, {int? currentId})
    : all = all.isEmpty ? const [Reading(id: 1)] : all {
    current = this.all.firstWhere(
      (r) => r.id == currentId,
      orElse: () => this.all.first,
    );
  }

  final List<Reading> all;
  late final Reading current;
}

/// The verses of the whole Quran in their order, counted from 0.
final class AyahOrder {
  new(this.surahs) {
    var sum = 0;
    for (final surah in surahs) {
      _before.add(sum);
      sum += surah.ayahCount;
    }
  }

  final List<Surah> surahs;

  /// Verses before each surah.
  final List<int> _before = [];

  int get total => _before.last + surahs.last.ayahCount;

  int indexOf(AyahRef ref) => _before[ref.surah - 1] + ref.ayah - 1;

  AyahRef ayahAt(int index) {
    var surah = surahs.length;
    while (_before[surah - 1] > index) {
      surah--;
    }
    return (surah: surah, ayah: index - _before[surah - 1] + 1);
  }

  /// How many verses may be turned too quickly without losing the way. Some
  /// are only a few letters long.
  static const _skippableAyahs = 3;

  /// The verse to read next: after the last one, and after the end of the
  /// Quran its beginning.
  AyahRef next(Reading reading) => switch (reading.last) {
    final last? => ayahAt((indexOf(last) + 1) % total),
    null => reading.start,
  };

  /// What [reading] gains when the verses from [first] to [last] were read.
  /// Nothing, unless they go on where it stopped.
  List<AyahRef> newAyahsIn(Reading reading, AyahRef first, AyahRef last) {
    final from = indexOf(next(reading));
    final to = indexOf(last);
    if (to < from || indexOf(first) > from + _skippableAyahs) return const [];
    return [for (var i = from; i <= to; i++) ayahAt(i)];
  }

  /// Whether the verses from [first] to [last] lie too far from the place of
  /// [reading] to go on from there.
  bool isAway(Reading reading, AyahRef first, AyahRef last) {
    final at = reading.last;
    // The end of the Quran is not far from its beginning, which comes next.
    if (at != null && indexOf(first) <= indexOf(at) && at == last) return false;
    final from = indexOf(next(reading));
    return indexOf(first) > from + _skippableAyahs ||
        indexOf(last) < from - 1 - _skippableAyahs;
  }
}
