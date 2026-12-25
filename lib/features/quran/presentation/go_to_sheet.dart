import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick a page or a juz. [at] is where they are now.
Future<AyahRef?> showGoToSheet(BuildContext context, {AyahRef? at}) =>
    showModalBottomSheet<AyahRef>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _GoToSheet(at: at),
    );

class _GoToSheet extends ConsumerStatefulWidget {
  const new({required this.at});
  final AyahRef? at;

  @override
  ConsumerState<_GoToSheet> createState() => _GoToSheetState();
}

class _GoToSheetState extends ConsumerState<_GoToSheet> {
  int? _page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final segments = ref.watch(segmentsProvider).value ?? const [];
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final quarters = ref.watch(quartersProvider).value ?? const [];
    if (segments.isEmpty || surahs.isEmpty) return const SizedBox(height: 200);
    final current = switch (widget.at) {
      final at? => segments.pageOf(at),
      null => 1,
    };
    final page = _page ?? current;
    final first = segments.firstWhere((s) => s.page >= page);
    final target = (surah: first.surah, ayah: first.firstAyah);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(l10n.goTo),
            const SizedBox(height: 8),
            SliderTile(
              label: l10n.page,
              value: page.toDouble(),
              format: (v) => format.digits(v.round()),
              min: 1,
              max: segments.last.page.toDouble(),
              defaultValue: current.toDouble(),
              onChanged: (v) => setState(() => _page = v.round()),
            ),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(target),
              child: Text(placeName(context, format, surahs, target)),
            ),
            if (quarters.length == 240) ...[
              const SizedBox(height: 20),
              Text(l10n.juz, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var juz = 1; juz <= 30; juz++)
                    Semantics(
                      label: format.digits(l10n.juzNumber(juz)),
                      excludeSemantics: true,
                      button: true,
                      onTap: () =>
                          Navigator.of(context)
                              .pop(quarters[(juz - 1) * 8].start),
                      child: SizedBox(
                        width: 52,
                        height: 48,
                        child: FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.all(6),
                          ),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(quarters[(juz - 1) * 8].start),
                          child: FittedBox(child: Text(format.digits(juz))),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
