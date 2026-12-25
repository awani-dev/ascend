import 'dart:async';
import 'dart:math';

import 'package:ascend/core/format.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/quran/presentation/surah_menu.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:ascend/features/zad/presentation/zad_reminder_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user choose verses to memorize. [from] is where they are reading.
Future<void> showAddVerses(BuildContext context, {AyahRef? from}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        // The keyboard must not cover the list of surahs.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _AddVerses(from: from),
          ),
        ),
      ),
    );

enum _Way { surah, verses, page, juz }

class _AddVerses extends ConsumerStatefulWidget {
  const new({required this.from});
  final AyahRef? from;

  @override
  ConsumerState<_AddVerses> createState() => _AddVersesState();
}

class _AddVersesState extends ConsumerState<_AddVerses> {
  /// From one verse, a few are enough to begin with.
  static const _fewVerses = 5;

  /// Al-Ikhlas, which is short and which many begin with.
  static const _firstSurah = 112;

  late _Way _way = widget.from == null ? _Way.surah : _Way.verses;
  late int? _surah = widget.from?.surah;
  late int _first = widget.from?.ayah ?? 1;
  int? _last;
  int _page = 604;
  int _juz = 30;
  bool _isKnown = false;
  bool _isSaving = false;

  /// The first surah to offer: a short one that is not on the list yet.
  static int _suggested(Hifz hifz) =>
      [_firstSurah, for (var surah = 114; surah > 0; surah--) surah].firstWhere(
        (surah) => !hifz.bySurah.containsKey(surah),
        orElse: () => _firstSurah,
      );

  void _chooseSurah(int surah) => setState(() {
    _surah = surah;
    _first = 1;
    _last = null;
  });

  Future<void> _add(List<HifzAyah> ayahs, String place) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = context.l10n.versesAdded(place);
    try {
      await ref.read(hifzProvider.notifier).save(ayahs);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(added)));
  }

  /// The chosen verses, and what to call them.
  (List<AyahRef>, String) _chosen(
    BuildContext context,
    Formatter format,
    AyahOrder order,
    List<QuranSegment> segments,
    List<QuranDivision> quarters,
    Surah surah,
    int last,
  ) {
    final l10n = context.l10n;
    switch (_way) {
      case _Way.surah || _Way.verses:
        final range = _way == _Way.surah
            ? (surah: surah.number, first: 1, last: surah.ayahCount)
            : (surah: surah.number, first: _first, last: last);
        return (
          [
            for (var ayah = range.first; ayah <= range.last; ayah++)
              (surah: surah.number, ayah: ayah),
          ],
          rangeName(format, order.surahs, range),
        );
      case _Way.page:
        return (
          [
            for (final segment in segments)
              if (segment.page == _page)
                for (var a = segment.firstAyah; a <= segment.lastAyah; a++)
                  (surah: segment.surah, ayah: a),
          ],
          format.digits(l10n.pageNumber(_page)),
        );
      case _Way.juz:
        final from = order.indexOf(quarters[(_juz - 1) * 8].start);
        final to = _juz == 30
            ? order.total
            : order.indexOf(quarters[_juz * 8].start);
        return (
          [for (var i = from; i < to; i++) order.ayahAt(i)],
          format.digits(l10n.juzNumber(_juz)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final order = ref.watch(ayahOrderProvider).value;
    final segments = ref.watch(segmentsProvider).value;
    final quarters = ref.watch(quartersProvider).value;
    final hifz = ref.watch(hifzProvider).value;
    if (order == null || segments == null || quarters == null || hifz == null) {
      return const SizedBox(height: 200);
    }
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final surah = order.surahs[(_surah ??= _suggested(hifz)) - 1];
    final last = min(
      surah.ayahCount,
      max(_first, _last ?? _first + _fewVerses - 1),
    );
    final (verses, place) = _chosen(
      context,
      format,
      order,
      segments,
      quarters,
      surah,
      last,
    );
    final added = hifz.adding(
      verses,
      ladder: ladder,
      knownSince: _isKnown ? ref.watch(zadDayProvider) : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.addVerses),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (way, label) in [
              (_Way.surah, l10n.surah),
              (_Way.verses, l10n.someVerses),
              (_Way.page, l10n.page),
              if (quarters.length == 240) (_Way.juz, l10n.juz),
            ])
              ChoiceChip(
                label: Text(label),
                selected: way == _way,
                onSelected: (_) => setState(() => _way = way),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_way == _Way.surah || _way == _Way.verses)
          SurahMenu(
            surahs: order.surahs,
            value: surah.number,
            onChanged: _chooseSurah,
          ),
        if (_way == _Way.verses && surah.ayahCount > 1) ...[
          const SizedBox(height: 8),
          SliderTile(
            label: l10n.fromVerse,
            value: _first.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: surah.ayahCount.toDouble(),
            defaultValue: 1,
            onChanged: (v) => setState(() {
              _first = v.round();
              _last = max(last, _first);
            }),
          ),
          SliderTile(
            label: l10n.toVerse,
            value: last.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: surah.ayahCount.toDouble(),
            defaultValue: surah.ayahCount.toDouble(),
            onChanged: (v) => setState(() {
              _last = v.round();
              _first = min(_first, _last!);
            }),
          ),
        ],
        if (_way == _Way.page)
          SliderTile(
            label: l10n.page,
            value: _page.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: segments.last.page.toDouble(),
            defaultValue: segments.last.page.toDouble(),
            onChanged: (v) => setState(() => _page = v.round()),
          ),
        if (_way == _Way.juz)
          SliderTile(
            label: l10n.juz,
            value: _juz.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: 30,
            defaultValue: 30,
            onChanged: (v) => setState(() => _juz = v.round()),
          ),
        const SizedBox(height: 4),
        SettingSwitch(
          title: l10n.knowAlready,
          subtitle: format.digits(l10n.knowAlreadyHint(ladder.spread)),
          value: _isKnown,
          onChanged: (v) => setState(() => _isKnown = v),
        ),
        // Asked once, and later found in the settings.
        if (hifz.byRef.isEmpty) const ZadReminderTile(),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            added.isEmpty
                ? l10n.alreadyOnList
                : '$place · ${format.digits(l10n.ayahCount(added.length))}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
          onPressed: added.isEmpty || _isSaving
              ? null
              : () => unawaited(_add(added, place)),
          child: Text(l10n.addVerses),
        ),
      ],
    );
  }
}
