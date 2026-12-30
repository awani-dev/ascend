import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/search_field.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/athkar_topic.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AthkarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AthkarScreen> createState() => _AthkarScreenState();
}

class _AthkarScreenState extends ConsumerState<AthkarScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loaded = ref.watch(athkarCategoriesProvider);
    final categories = loaded.value ?? const [];
    final hasFailed = loaded.hasError && !loaded.hasValue;
    final byId = {for (final c in categories) c.id: c};
    final saved = [
      for (final id in ref.watch(savedAthkarProvider).value ?? const <String>[])
        ?byId[id],
    ];
    final active = ref.watch(activeAthkarProvider)?.period;
    final searching = _query.trim().length > 1;
    return ScrollPage(
      title: l10n.navAthkar,
      returnsToTop: true,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          sliver: SliverToBoxAdapter(
            child: SearchField(
              hint: l10n.searchAthkar,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        ),
        if (searching)
          _Results(query: _query.trim())
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(
              children: [
                if (hasFailed)
                  Unread(
                    hasFailed: true,
                    onRetry: () => ref.invalidate(athkarCategoriesProvider),
                  )
                else
                  _Periods(
                    morning: byId[AthkarCategory.morningId],
                    evening: byId[AthkarCategory.eveningId],
                    active: active,
                  ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: _rowPadding,
                        leading: const IconBadge(
                          Icons.touch_app_outlined,
                          hue: Hue.teal,
                        ),
                        title: Text(l10n.tasbeeh),
                        subtitle: Text(l10n.tasbeehHint),
                        trailing: const Icon(Icons.chevron_right_outlined),
                        onTap: () => unawaited(context.push('/tasbeeh')),
                      ),
                      for (final id in AthkarCategory.featuredIds)
                        if (byId[id] case final category?)
                          _FeaturedRow(category: category),
                    ],
                  ),
                ),
                if (saved.isNotEmpty)
                  ..._group(l10n.saved, [
                    for (final category in saved)
                      _CategoryTile(category: category),
                  ]),
                if (!hasFailed)
                  ..._group(l10n.allAthkar, [
                    for (final topic in AthkarTopic.values)
                      _Topic(topic: topic, categories: categories),
                  ]),
              ],
            ),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 72)),
      ],
    );
  }
}

/// [rows] in a card, under a heading.
List<Widget> _group(String title, List<Widget> rows) => [
  SectionHeading(title, padding: const EdgeInsets.fromLTRB(4, 20, 4, 8)),
  Card(
    clipBehavior: Clip.antiAlias,
    child: Column(children: rows),
  ),
];

void _open(BuildContext context, String id) =>
    unawaited(context.push('/read-athkar/$id'));

const _rowPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 6);

/// Morning and evening, each in its own sky. They stand side by side, or one
/// above the other when large text needs the room.
class _Periods extends StatelessWidget {
  const new({
    required this.morning,
    required this.evening,
    required this.active,
  });

  final AthkarCategory? morning;
  final AthkarCategory? evening;
  final AthkarPeriod? active;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      if (morning case final category?)
        _SkyTile(
          category: category,
          moment: SkyMoment.sunrise,
          isNow: active == AthkarPeriod.morning,
        ),
      if (evening case final category?)
        _SkyTile(
          category: category,
          moment: SkyMoment.maghrib,
          isNow: active == AthkarPeriod.evening,
        ),
    ];
    if (context.hasLargeText) {
      return Column(spacing: 12, children: tiles);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [for (final tile in tiles) Expanded(child: tile)],
      ),
    );
  }
}

class _SkyTile extends ConsumerWidget {
  const new({
    required this.category,
    required this.moment,
    required this.isNow,
  });

  final AthkarCategory category;
  final SkyMoment moment;
  final bool isNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final isSaid = ref.watch(isAthkarSaidProvider(category.id));
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.card,
        side: isNow && !isSaid
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _open(context, category.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 104, child: SkyScene(moment)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title(context),
                    style: titleStyle(text.titleLarge),
                  ),
                  const SizedBox(height: 4),
                  if (isSaid)
                    Text(context.l10n.doneToday, style: text.bodyMedium)
                  else if (isNow)
                    Text(context.l10n.timeForThis, style: text.bodyMedium)
                  else
                    ValuePill(_countOf(context, ref, category)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `19 athkar`. After prayer it depends on the prayer.
String _countOf(BuildContext context, WidgetRef ref, AthkarCategory category) {
  final items = category.id == AthkarCategory.afterPrayerId
      ? ref.watch(athkarItemsProvider(category.id)).value
      : null;
  return ref
      .formatter(context)
      .digits(context.l10n.athkarCount(items?.length ?? category.count));
}

class _FeaturedRow extends ConsumerWidget {
  const new({required this.category});
  final AthkarCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: _rowPadding,
    leading: switch (category.id) {
      AthkarCategory.beforeSleepId => const IconBadge(
        Icons.bedtime_outlined,
        hue: Hue.violet,
      ),
      AthkarCategory.wakingUpId => const IconBadge(
        Icons.light_mode_outlined,
        hue: Hue.amber,
      ),
      _ => const IconBadge.art(DrawnIcon(Glyph.heart), hue: Hue.rose),
    },
    title: Text(category.title(context)),
    subtitle: Text(
      ref.watch(dueAthkarProvider)?.categoryId == category.id
          ? context.l10n.timeForThis
          : _countOf(context, ref, category),
    ),
    onTap: () => _open(context, category.id),
  );
}

/// One topic, which unfolds into its chapters.
class _Topic extends StatelessWidget {
  const new({required this.topic, required this.categories});

  final AthkarTopic topic;
  final List<AthkarCategory> categories;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, hue, title) = switch (topic) {
      AthkarTopic.daily => (Icons.home_outlined, Hue.green, l10n.topicDaily),
      AthkarTopic.prayer => (Icons.mosque_outlined, Hue.teal, l10n.topicPrayer),
      AthkarTopic.sleep => (
        Icons.bedtime_outlined,
        Hue.violet,
        l10n.topicSleep,
      ),
      AthkarTopic.hardship => (
        Icons.shield_outlined,
        Hue.blue,
        l10n.topicHardship,
      ),
      AthkarTopic.praise => (
        Icons.auto_awesome_outlined,
        Hue.amber,
        l10n.topicPraise,
      ),
      AthkarTopic.people => (Icons.people_outlined, Hue.rose, l10n.topicPeople),
      AthkarTopic.food => (
        Icons.restaurant_outlined,
        Hue.orange,
        l10n.topicFood,
      ),
      AthkarTopic.travel => (
        Icons.luggage_outlined,
        Hue.green,
        l10n.topicTravel,
      ),
      AthkarTopic.hajj => (Icons.landscape_outlined, Hue.amber, l10n.topicHajj),
      AthkarTopic.weather => (
        Icons.cloud_outlined,
        Hue.blue,
        l10n.topicWeather,
      ),
      AthkarTopic.illness => (
        Icons.healing_outlined,
        Hue.rose,
        l10n.topicIllness,
      ),
    };
    return ExpansionTile(
      key: PageStorageKey(topic),
      tilePadding: _rowPadding,
      // The card around it is the frame.
      shape: const Border(),
      leading: IconBadge(icon, hue: hue),
      title: Text(title),
      children: [
        for (final category in topic.of(categories))
          _CategoryTile(category: category),
      ],
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const new({required this.category});
  final AthkarCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    title: Text(category.title(context)),
    subtitle: Text(_countOf(context, ref, category)),
    onTap: () => _open(context, category.id),
  );
}

class _Results extends ConsumerWidget {
  const new({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(athkarSearchProvider(query));
    final hits = results.value;
    if (hits == null) {
      return SliverToBoxAdapter(
        child: Unread(
          hasFailed: results.hasError,
          onRetry: () => ref.invalidate(athkarSearchProvider(query)),
        ),
      );
    }
    if (hits.isEmpty) {
      return const SliverToBoxAdapter(child: EmptyState.search());
    }
    return SliverList.builder(
      itemCount: hits.length,
      itemBuilder: (context, index) {
        final (:category, :dhikr) = hits[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 4,
          ),
          title: Text(
            dhikr.arabic,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            style: ref.arabicStyle(dhikr.arabic, 19),
          ),
          subtitle: Text(category.title(context)),
          onTap: () => _open(context, category.id),
        );
      },
    );
  }
}
