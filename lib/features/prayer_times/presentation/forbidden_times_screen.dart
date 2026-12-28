import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Which prayers are allowed in the forbidden times, and where the schools
/// differ. The positions are those of the Kuwaiti Encyclopedia of Fiqh, 7:180
/// to 183, and of dorar.net/feqhia/1306, 1309 and 1312.
class ForbiddenTimesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final day = ref
        .watch(prayerScheduleProvider)
        ?.day(ref.watch(todayProvider))
        .valueOrNull;
    return ScrollPage(
      title: l10n.forbiddenTimes,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (day != null && day.forbidden.isNotEmpty)
              ForbiddenTimesCard(day, leadsToRulings: false),
            SettingsHeading(l10n.whichPrayersAllowed),
            _Ruling(
              title: l10n.todaysAsr,
              note: l10n.todaysAsrNote,
              allowedBy: l10n.allFourSchools,
              hadith: ('Sahih al-Bukhari 579', 'صحيح البخاري، برقم 579', 579),
            ),
            _Ruling(
              title: l10n.funeralAfterFajrAsr,
              note: l10n.funeralNote,
              allowedBy: l10n.allFourSchools,
            ),
            _Ruling(
              title: l10n.missedPrayer,
              note: l10n.missedPrayerNote,
              allowedBy: l10n.schoolsButHanafi,
              refused: l10n.notAtThreeTimes,
              refusedBy: l10n.schoolHanafi,
              hadith: ('Sahih al-Bukhari 597', 'صحيح البخاري، برقم 597', 597),
            ),
            _Ruling(
              title: l10n.prayerWithReason,
              note: l10n.prayerWithReasonNote,
              allowedBy: l10n.shafiiAndOthers,
              refusedBy: l10n.schoolsButShafii,
              hadith: ('Sahih al-Bukhari 444', 'صحيح البخاري، برقم 444', 444),
            ),
            _Ruling(
              title: l10n.otherVoluntary,
              note: l10n.otherVoluntaryNote,
              refusedBy: l10n.allFourSchools,
            ),
            SettingsHeading(l10n.forbiddenExceptions),
            _Words([Text(l10n.middayMaliki), Text(l10n.meccaExceptions)]),
            SettingsHeading(l10n.whyForbidden),
            _Words([
              Text(l10n.whyForbiddenText),
              const _Hadith(
                'Sahih Muslim 832',
                'صحيح مسلم، برقم 832',
                HadithReference.muslim(832),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: HintText(l10n.forbiddenSummaryNote),
            ),
          ],
        ),
      ],
    );
  }
}

/// One kind of prayer, and who allows it in the forbidden times.
class _Ruling extends StatelessWidget {
  const new({
    required this.title,
    required this.note,
    this.allowedBy,
    this.refusedBy,
    this.refused,
    this.hadith,
  });

  final String title;
  final String note;
  final String? allowedBy;
  final String? refusedBy;

  /// Where it is only refused at some of the times.
  final String? refused;

  /// Its place in al-Bukhari, in Latin and Arabic letters.
  final (String, String, int)? hadith;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: _Words([
        Semantics(header: true, child: Text(title, style: text.titleMedium)),
        if (allowedBy case final who?)
          _Position(Icons.check_circle_outlined, l10n.isAllowed, who),
        if (refusedBy case final who?)
          _Position(Icons.block_outlined, refused ?? l10n.isNotAllowed, who),
        HintText(note),
        if (hadith case (final latin, final arabic, final number))
          _Hadith(latin, arabic, HadithReference.bukhari(number)),
      ]),
    );
  }
}

/// What some of the schools hold, and which ones.
class _Position extends StatelessWidget {
  const new(this.icon, this.position, this.who);
  final IconData icon;
  final String position;
  final String who;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: .start,
        spacing: Space.md,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(position, style: text.titleSmall),
                Text(who, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The hadith in one line. Its book tells the grade, and a tap opens it.
class _Hadith extends ConsumerWidget {
  const new(this.latin, this.arabic, this.reference);
  final String latin;
  final String arabic;
  final HadithReference reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Tooltip(
    message: context.l10n.openSource,
    child: TextButton.icon(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () => unawaited(openSource(context, ref, reference)),
      icon: const Icon(Icons.verified_outlined, size: 20),
      label: Text(
        ref
            .formatter(context)
            .digits(context.languageCode == 'ar' ? arabic : latin),
      ),
    ),
  );
}

class _Words extends StatelessWidget {
  const new(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 10,
        children: children,
      ),
    ),
  );
}
