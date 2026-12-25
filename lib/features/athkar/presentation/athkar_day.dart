import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The day whose athkar are said now. It begins at Fajr.
final athkarDayProvider = Provider.autoDispose<CivilDate>((ref) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return ref.watch(todayProvider);
  return const AthkarWindows().dayAt(schedule, ref.watch(nowProvider));
});
