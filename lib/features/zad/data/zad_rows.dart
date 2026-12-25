import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';

// How Zad is written into the rows of the database. Reading returns null for
// a row that is damaged. The backup checks its rows with the same functions.

List<Object?> writeHifz(HifzAyah ayah) => [
  ayah.ref.surah,
  ayah.ref.ayah,
  ayah.place,
  ayah.memory?.step,
  ayah.memory?.due.toString(),
  ayah.memory?.last.toString(),
  jsonEncode({
    for (final MapEntry(:key, :value) in ayah.slips.entries) '$key': value,
  }),
];

HifzAyah? tryReadHifz(List<Object?> row) {
  if (row case [
    final int surah,
    final int ayah,
    final int place,
    final int? step,
    final String? due,
    final String? last,
    final String slips,
  ]) {
    final ref = _tryReadRef(surah, ayah);
    final words = _tryReadSlips(slips);
    if (ref == null || words == null) return null;
    final memory = switch ((step, tryReadDate(due), tryReadDate(last))) {
      (final step?, final due?, final last?)
          when step >= 0 && step <= ReviewLadder.maxStep =>
        Memory(step: step, due: due, last: last),
      _ => null,
    };
    final isWaiting = step == null && due == null && last == null;
    if (memory == null && !isWaiting) return null;
    return HifzAyah(ref: ref, place: place, memory: memory, slips: words);
  }
  return null;
}

HifzAnswer? tryReadAnswer(List<Object?> row) {
  if (row case [
    final int _,
    final String day,
    final int surah,
    final int ayah,
    final String recall,
    final int seconds,
  ]) {
    if ((
          tryReadDate(day),
          _tryReadRef(surah, ayah),
          Recall.values.asNameMap()[recall],
        )
        case (final day?, final ref?, final recall?)) {
      return HifzAnswer(day: day, ref: ref, recall: recall, seconds: seconds);
    }
  }
  return null;
}

({CivilDate day, ZadStep step})? tryReadStep(List<Object?> row) {
  if (row case [final String day, final String step]) {
    if ((tryReadDate(day), ZadStep.values.asNameMap()[step]) case (
      final day?,
      final step?,
    )) {
      return (day: day, step: step);
    }
  }
  return null;
}

ZadPause? tryReadPause(List<Object?> row) {
  if (row case [final String first, final String? last]) {
    final from = tryReadDate(first);
    final to = tryReadDate(last);
    if (from == null || (last != null && to == null)) return null;
    return ZadPause(first: from, last: to);
  }
  return null;
}

AyahRef? _tryReadRef(int surah, int ayah) =>
    surah >= 1 && surah <= 114 && ayah >= 1 && ayah <= 286
    ? (surah: surah, ayah: ayah)
    : null;

CivilDate? tryReadDate(Object? text) {
  if (text is! String) return null;
  try {
    final date = CivilDate.parse(text);
    // 2026-02-31 would quietly become a day in March.
    return '$date' == text ? date : null;
  } on Object {
    return null;
  }
}

Map<int, int>? _tryReadSlips(String text) {
  try {
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(text) as Map<String, Object?>).entries)
        int.parse(key): value! as int,
    };
  } on Object {
    return null;
  }
}
