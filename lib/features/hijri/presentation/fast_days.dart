import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Where it is narrated: the book and the number, in Arabic or English like
/// every other source in the app.
typedef _Source = ({String ar, String en, HadithReference reference});

const _Source _forbidden = (
  ar: 'البخاري، برقم 1990، ومسلم، برقم 1141',
  en: 'Sahih al-Bukhari 1990, Sahih Muslim 1141',
  reference: HadithReference.bukhari(1990),
);

/// The name of a fast, its colour in the calendar and what it rests on.
extension FastDayLook on FastDay {
  /// Ramadan is a duty, and the others are not.
  Color color(ColorScheme colors) => this == FastDay.ramadan
      ? colors.primaryContainer
      : colors.tertiaryContainer;

  Color ink(ColorScheme colors) => this == FastDay.ramadan
      ? colors.onPrimaryContainer
      : colors.onTertiaryContainer;

  /// Such as "Fasting · White Days".
  String title(AppLocalizations l) => '${l.fasting} · ${_name(l)}';

  String _name(AppLocalizations l) => switch (this) {
    FastDay.ramadan => l.hijriMonth9,
    FastDay.shawwal => l.fastShawwal,
    FastDay.arafah => l.eventArafah,
    FastDay.ashura => l.fastAshura,
    FastDay.whiteDays => l.fastWhiteDays,
  };

  String? _hint(AppLocalizations l) => switch (this) {
    FastDay.shawwal => l.fastShawwalHint,
    FastDay.arafah => l.fastArafahHint,
    FastDay.whiteDays => l.fastWhiteDaysHint,
    FastDay.ramadan || FastDay.ashura => null,
  };

  /// Nobody asks where the fast of Ramadan comes from.
  _Source? get _source => switch (this) {
    FastDay.ramadan => null,
    FastDay.shawwal => (
      ar: 'مسلم، برقم 1164',
      en: 'Sahih Muslim 1164',
      reference: const HadithReference.muslim(1164),
    ),
    FastDay.arafah => (
      ar: 'مسلم، برقم 1162، والبخاري، برقم 1988',
      en: 'Sahih Muslim 1162, Sahih al-Bukhari 1988',
      reference: const HadithReference.muslim(1162),
    ),
    FastDay.ashura => (
      ar: 'مسلم، برقم 1162 و1134',
      en: 'Sahih Muslim 1162, 1134',
      reference: const HadithReference.muslim(1162),
    ),
    FastDay.whiteDays => (
      ar: 'النسائي، برقم 2424',
      en: "Sunan an-Nasa'i 2424",
      reference: const HadithReference(
        'sunnah.com/nasai:2424',
        grade: HadithGrade.hasan,
        by: HadithScholar.albani,
      ),
    ),
  };
}

/// Which fast falls on a day, or that nobody fasts then, and where that is
/// narrated.
class FastNote extends ConsumerWidget {
  const new(this.date, {super.key});

  final HijriDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fast = FastDay.on(date);
    final (title, hint, source) = FastDay.isForbidden(date)
        ? (l10n.noFastingDay, null, _forbidden)
        : (fast?.title(l10n), fast?._hint(l10n), fast?._source);
    if (title == null) return const SizedBox.shrink();
    final format = ref.formatter(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Column(
        crossAxisAlignment: .start,
        spacing: Space.xs,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (hint != null) Text(format.digits(hint)),
          if (source != null)
            HadithSource(
              source: context.languageCode == 'ar' ? source.ar : source.en,
              reference: source.reference,
            ),
        ],
      ),
    );
  }
}
