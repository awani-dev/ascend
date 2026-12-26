import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick a page or a juz. [at] is where they are now.
Future<AyahRef?> showGoToSheet(BuildContext context, {AyahRef? at}) =>
    showSheet<AyahRef>(context, (_) => _GoToSheet(at: at));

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
    final juzStarts = ref.watch(quartersProvider).value?.juzStarts ?? const [];
    if (segments.isEmpty || surahs.isEmpty) return const SizedBox(height: 200);
    final current = switch (widget.at) {
      final at? => segments.pageOf(at),
      null => 1,
    };
    final page = _page ?? current;
    final first = segments.firstWhere((s) => s.page >= page);
    final target = (surah: first.surah, ayah: first.firstAyah);
    return SheetBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(l10n.goTo),
          const SizedBox(height: 8),
          NumberSlider(
            label: l10n.page,
            value: page,
            max: segments.last.page,
            defaultValue: current,
            onChanged: (page) => setState(() => _page = page),
          ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(target),
            child: Text(placeName(context, format, surahs, target)),
          ),
          if (juzStarts.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(l10n.juz, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, start) in juzStarts.indexed)
                  Semantics(
                    label: format.digits(l10n.juzNumber(index + 1)),
                    excludeSemantics: true,
                    button: true,
                    onTap: () => Navigator.of(context).pop(start),
                    child: SizedBox(
                      width: 52,
                      height: 48,
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.all(6),
                        ),
                        onPressed: () => Navigator.of(context).pop(start),
                        child: FittedBox(child: Text(format.digits(index + 1))),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
