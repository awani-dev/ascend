import 'dart:async';
import 'dart:math';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How well one surah is known, and the way to stop reviewing it.
Future<void> showHifzSurah(
  BuildContext context,
  List<Surah> surahs,
  int number,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: _HifzSurah(surahs: surahs, surah: surahs[number - 1]),
    ),
  ),
);

class _HifzSurah extends ConsumerStatefulWidget {
  const new({required this.surahs, required this.surah});

  final List<Surah> surahs;
  final Surah surah;

  @override
  ConsumerState<_HifzSurah> createState() => _HifzSurahState();
}

class _HifzSurahState extends ConsumerState<_HifzSurah> {
  int _first = 1;
  late int _last = widget.surah.ayahCount;

  Future<void> _stop(List<HifzAyah> ayahs, String place) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // This sheet is gone by the time it can be undone.
    final hifz = ref.read(hifzProvider.notifier);
    final confirmed = await confirm(
      context,
      action: l10n.stopReviewing,
      text: l10n.stopReviewingAsk(place),
    );
    if (!confirmed) return;
    await hifz.remove(ayahs.map((ayah) => ayah.ref));
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.stoppedReviewing(place)),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => unawaited(hifz.save(ayahs)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final hifz = ref.watch(hifzProvider).value;
    if (hifz == null) return const SizedBox(height: 200);
    final surah = widget.surah;
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final memory = hifz.memoryOf(surah, ladder, ref.watch(zadDayProvider));
    final chosen = [
      for (final ayah in hifz.bySurah[surah.number] ?? const <HifzAyah>[])
        if (ayah.ref.ayah >= _first && ayah.ref.ayah <= _last) ayah,
    ];
    final place = rangeName(format, widget.surahs, (
      surah: surah.number,
      first: _first,
      last: _last,
    ));
    final count = surah.ayahCount.toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: StarBadge(
            format.digits(surah.number),
            filled: memory == SurahMemory.firm,
          ),
          title: SectionHeading(surah.name(context)),
          subtitle: Text(
            [
              memory.nameIn(context),
              format.digits(
                l10n.ofVerses('${hifz.learnedIn(surah)}', '${surah.ayahCount}'),
              ),
            ].join(' · '),
          ),
        ),
        HintText(l10n.hifzFirmMeaning),
        const SizedBox(height: 12),
        const Divider(height: 32),
        if (surah.ayahCount > 1) ...[
          SliderTile(
            label: l10n.fromVerse,
            value: _first.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: count,
            defaultValue: 1,
            onChanged: (v) => setState(() {
              _first = v.round();
              _last = max(_last, _first);
            }),
          ),
          SliderTile(
            label: l10n.toVerse,
            value: _last.toDouble(),
            format: (v) => format.digits(v.round()),
            min: 1,
            max: count,
            defaultValue: count,
            onChanged: (v) => setState(() {
              _last = v.round();
              _first = min(_first, _last);
            }),
          ),
          const SizedBox(height: 4),
        ],
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
            minimumSize: ButtonSize.other,
          ),
          onPressed: chosen.isEmpty
              ? null
              : () => unawaited(_stop(chosen, place)),
          child: Text('${l10n.stopReviewing}: $place'),
        ),
      ],
    );
  }
}
