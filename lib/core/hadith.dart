enum HadithGrade { sahih, hasan }

/// Whose book of sahih hadiths has it, or who graded it.
enum HadithScholar {
  bukhari('al-Bukhari', 'البخاري'),
  muslim('Muslim', 'مسلم'),
  albani('al-Albani', 'الألباني');

  new(this.latin, this.arabic);

  final String latin;
  final String arabic;
}

/// Where a hadith can be read, and how sure it is.
final class HadithReference {
  const new(this.link, {required this.grade, required this.by});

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
}
