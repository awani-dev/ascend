import 'dart:async';

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/calendar_files.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/month_page.dart';
import 'package:ascend/features/sharing/presentation/file_buttons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Offers the times of the month on show, or of another period, as a file.
Future<void> showCalendarSheet(
  BuildContext context, {
  required PrayerSchedule schedule,
  required MonthSpan month,
  required bool isHijri,
}) => showSheet(
  context,
  (_) => _CalendarSheet(schedule: schedule, month: month, isHijri: isHijri),
);

enum _Period { month, ramadan, year, own }

class _CalendarSheet extends ConsumerStatefulWidget {
  const new({
    required this.schedule,
    required this.month,
    required this.isHijri,
  });

  final PrayerSchedule schedule;
  final MonthSpan month;
  final bool isHijri;

  @override
  ConsumerState<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends ConsumerState<_CalendarSheet> {
  var _period = _Period.month;
  bool _isPdf = true;
  late MonthSpan _own = widget.month;

  HijriDate? _hijri(CivilDate date) => ref.read(hijriOfDayProvider(date));

  /// The Ramadan that is on, or the next one. Null outside the calendar.
  late final MonthSpan? _ramadan = () {
    var span = MonthSpan.hijri(ref.read(todayProvider), _hijri);
    while (span != null && !_hijri(span.first)!.isRamadan) {
      span = MonthSpan.hijri(span.last.addDays(1), _hijri);
    }
    return span;
  }();

  /// A Hijri month may begin in the year before.
  late final int _year = switch (ref.read(todayProvider)) {
    final today when widget.month.contains(today) => today.year,
    _ => widget.month.first.year,
  };

  MonthSpan get _span => switch (_period) {
    .month => widget.month,
    .ramadan => _ramadan!,
    .year => MonthSpan(
      CivilDate(_year, 1, 1),
      CivilDate(_year + 1, 1, 1).differenceInDays(CivilDate(_year, 1, 1)),
    ),
    .own => _own,
  };

  /// Whether a page is a Hijri month.
  bool get _byHijri => switch (_period) {
    .month => widget.isHijri,
    .ramadan => true,
    .year || .own => false,
  };

  Future<void> _choose(_Period period) async {
    if (period == .own) {
      final year = ref.read(todayProvider).year;
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(year - 1),
        lastDate: DateTime(year + 2, 12, 31),
        initialDateRange: _period == .own
            ? DateTimeRange(
                start: _own.first.asLocalMidnight,
                end: _own.last.asLocalMidnight,
              )
            : null,
      );
      if (picked == null || !mounted) return;
      final first = CivilDate.of(picked.start);
      _own = MonthSpan(
        first,
        CivilDate.of(picked.end).differenceInDays(first) + 1,
      );
    }
    setState(() => _period = period);
  }

  Future<NewFile> _make() async {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final place = widget.schedule.place;
    final placeName = place.nameFor(context.languageCode);
    final span = _span;
    final name = 'ascend-${span.first}_${span.last}';
    if (!_isPdf) {
      return (
        name: '$name.ics',
        type: 'text/calendar',
        bytes: prayerCalendar(
          widget.schedule.days(span.first, span.length),
          name: (prayer, day) => format.prayer(prayer, weekday: day.weekday),
          title: '${l10n.prayerTimes} · $placeName',
          place: placeName,
          madeAt: ref.read(servicesProvider).clock.nowUtc(),
        ),
      );
    }
    final method = format.method(ref.read(settingsProvider).calculation.method);
    final byHijri = _byHijri;
    String hijriMonth(CivilDate date) => switch (_hijri(date)) {
      final day? => format.hijriMonthYear(day),
      null => '',
    };
    String range(String from, String to) => from == to ? to : '$from – $to';
    final font = Theme.of(context).textTheme.bodyLarge!;
    final direction = Directionality.of(context);
    // All are put together first: the sheet may close while they are drawn.
    final pages = <MonthPage>[];
    for (var first = span.first; first.compareTo(span.last) <= 0;) {
      final month =
          (byHijri ? MonthSpan.hijri(first, _hijri) : null) ??
          MonthSpan.gregorian(first);
      final last = month.last.compareTo(span.last) < 0 ? month.last : span.last;
      final gregorian = range(format.month(first), format.month(last));
      final hijri = range(hijriMonth(first), hijriMonth(last));
      pages.add(
        MonthPage(
          title: byHijri ? hijri : gregorian,
          lines: [if (byHijri) gregorian else hijri, '$placeName · $method'],
          names: ['', '', '', for (final p in Prayer.values) format.prayer(p)],
          rows: [
            for (final day in widget.schedule.days(
              first,
              last.differenceInDays(first) + 1,
            ))
              (
                cells: [
                  format.weekdayShort(day.date.weekday),
                  ..._dates(day.date, byHijri: byHijri),
                  for (final prayer in Prayer.values)
                    format.time(day[prayer], place.zoneId),
                ],
                isFriday: day.date.weekday == DateTime.friday,
              ),
          ],
          font: font,
          direction: direction,
        ),
      );
      first = last.addDays(1);
    }
    return (
      name: '$name.pdf',
      type: 'application/pdf',
      bytes: pdfOf(
        [for (final page in pages) await page.pack()],
        width: MonthPage.width,
        height: MonthPage.height,
      ),
    );
  }

  /// The day in the calendar of the page, then the date in the other one.
  List<String> _dates(CivilDate date, {required bool byHijri}) {
    final format = ref.formatter(context);
    final hijri = _hijri(date);
    final day = format.digits(date.day);
    final hijriDay = hijri == null ? '' : format.digits(hijri.day);
    return byHijri
        ? [hijriDay, '$day ${format.monthName(date.month)}']
        : [
            day,
            if (hijri == null)
              ''
            else
              '$hijriDay ${format.hijriMonth(hijri.month)}',
          ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final month = widget.month;
    final span = _span;
    return SheetBody(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: Space.md,
        children: [
          SectionHeading(l10n.downloadTimes),
          ChoiceChips(
            {
              _Period.month: switch (_hijri(month.first)) {
                final day? when widget.isHijri => format.hijriMonthYear(day),
                _ => format.month(month.first),
              },
              // Not twice, when it is the month on show.
              if (_ramadan case final ramadan?
                  when !widget.isHijri || ramadan.first != month.first)
                _Period.ramadan: format.hijriMonthYear(_hijri(ramadan.first)!),
              _Period.year: format.digits(_year),
              _Period.own: l10n.ownPeriod,
            },
            chosen: _period,
            onChosen: (period) => unawaited(_choose(period)),
          ),
          HintText(
            '${format.fullDate(span.first)} – ${format.fullDate(span.last)}',
          ),
          ChoiceChips(
            {true: l10n.filePdf, false: l10n.fileCalendar},
            chosen: _isPdf,
            onChosen: (isPdf) => setState(() => _isPdf = isPdf),
          ),
          if (!_isPdf) HintText(l10n.fileCalendarHint),
          FileButtons(make: _make),
        ],
      ),
    );
  }
}
