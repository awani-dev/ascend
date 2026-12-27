enum HadithGrade { sahih, hasan }

/// Whose book of sahih hadiths has it, or who graded it. The names of the
/// values stand in `tool/sources/athkar/references.json`.
enum HadithScholar {
  bukhari('al-Bukhari', 'البخاري'),
  muslim('Muslim', 'مسلم'),
  albani('al-Albani', 'الألباني'),
  hakim('al-Hakim', 'الحاكم'),
  shakir('Ahmad Shakir', 'أحمد شاكر'),
  ibnHajar('Ibn Hajar', 'ابن حجر');

  new(this.latin, this.arabic);

  final String latin;
  final String arabic;
}

/// Where a hadith can be read, and how sure it is.
final class HadithReference {
  const new(
    this.link, {
    required this.grade,
    required this.by,
    this.isCompanion = false,
  });

  const new bukhari(int number)
    : this(
        'sunnah.com/bukhari:$number',
        grade: HadithGrade.sahih,
        by: HadithScholar.bukhari,
      );

  const new muslim(int number)
    : this(
        'sunnah.com/muslim:$number',
        grade: HadithGrade.sahih,
        by: HadithScholar.muslim,
      );

  /// Without `https://`.
  final String link;
  final HadithGrade grade;
  final HadithScholar by;

  /// The words are those of a Companion, not of the Prophet ﷺ.
  final bool isCompanion;
}
