import 'dart:async';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/search_field.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/continue_card.dart';
import 'package:ascend/features/quran/presentation/go_to_sheet.dart';
import 'package:ascend/features/quran/presentation/quran_lists.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/presentation/today_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class QuranScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loaded = ref.watch(surahsProvider);
    final surahs = loaded.value ?? const [];
    final resume = ref.watch(settingsProvider.select((s) => s.quran.resume));
    final hasZad = ref.watch(settingsProvider.select((s) => s.zad.isShown));
    final reading = ref.watch(readingsProvider).value?.current;
    final query = _query.trim();
    return DefaultTabController(
      length: 3,
      child: PageFrame(
        body: BackToTop(
          isNested: true,
          child: ReadableWidth(
            child: NestedScrollView(
              headerSliverBuilder: (_, _) => [
                PageTitleBar(title: l10n.navQuran),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: SearchField(
                      hint: l10n.searchQuran,
                      action: _GoTo(at: reading?.place),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                ),
                if (query.isEmpty) ...[
                  if (resume && reading != null && surahs.isNotEmpty)
                    SliverToBoxAdapter(
                      child: ContinueCard(surahs: surahs, reading: reading),
                    ),
                  if (hasZad && surahs.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: TodayCard(surahs: surahs),
                      ),
                    ),
                  const SliverToBoxAdapter(child: _Tabs()),
                ],
              ],
              // Rows paint their colour on the nearest material. On a small
              // screen that of the page would show it behind the cards.
              body: Material(
                type: MaterialType.transparency,
                clipBehavior: Clip.hardEdge,
                child: !loaded.hasValue
                    ? Unread(
                        hasFailed: loaded.hasError,
                        onRetry: () => ref.invalidate(surahsProvider),
                      )
                    : query.isNotEmpty
                    ? QuranSearchResults(query: query, surahs: surahs)
                    : TabBarView(
                        children: [
                          SurahList(surahs: surahs),
                          JuzList(surahs: surahs),
                          BookmarkList(surahs: surahs),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The three ways into the Quran, as one rounded switch.
class _Tabs extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: Corners.track,
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: Corners.card,
        ),
        splashBorderRadius: Corners.card,
        labelColor: colors.onSecondaryContainer,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        tabs: [
          for (final label in [l10n.surahs, l10n.juz, l10n.bookmarks])
            Tab(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
            ),
        ],
      ),
    );
  }
}

/// Opens a page or juz by its number. In words, because no icon says it, while
/// large text still leaves room for them.
class _GoTo extends StatelessWidget {
  const new({required this.at});
  final AyahRef? at;

  Future<void> _open(BuildContext context) async {
    final to = await showGoToSheet(context, at: at);
    if (to != null && context.mounted) openAyah(context, to);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return isLarge
        ? IconButton(
            tooltip: l10n.goToPageOrJuz,
            onPressed: () => unawaited(_open(context)),
            icon: const Icon(Icons.find_in_page_outlined),
          )
        : Tooltip(
            message: l10n.goToPageOrJuz,
            child: TextButton(
              onPressed: () => unawaited(_open(context)),
              child: Text(l10n.goTo),
            ),
          );
  }
}
