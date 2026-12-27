/// Counting adhkar. Every text here is reported in Sahih al-Bukhari or Sahih
/// Muslim. A number is given only where a narration states one.
library;

import 'package:ascend/core/hadith.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';

const _subhanAllah = (
  arabic: 'سُبْحَانَ اللَّهِ',
  latin: 'Subhan Allah',
  meaning: (
    ar: 'تنزيه الله عن كل نقص',
    en: 'Glory be to Allah',
    fr: 'Gloire à Allah',
  ),
);
const _alhamdulillah = (
  arabic: 'الْحَمْدُ لِلَّهِ',
  latin: 'Alhamdu lillah',
  meaning: (
    ar: 'الثناء على الله',
    en: 'Praise be to Allah',
    fr: 'Louange à Allah',
  ),
);
const _allahuAkbar = (
  arabic: 'اللَّهُ أَكْبَرُ',
  latin: 'Allahu akbar',
  meaning: (
    ar: 'الله أعظم من كل شيء',
    en: 'Allah is the Greatest',
    fr: 'Allah est le Plus Grand',
  ),
);
const _tahlil = (
  arabic:
      'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ '
      'وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
  latin:
      'La ilaha illa Allahu wahdahu la sharika lah, lahul-mulku wa '
      'lahul-hamdu wa huwa ‘ala kulli shay’in qadir',
  meaning: (
    ar: 'لا معبود بحق إلا الله',
    en:
        'None has the right to be worshipped but Allah alone, without partner. '
        'His is the dominion and His is the praise, and He is able to do all '
        'things',
    fr:
        'Nul ne mérite d’être adoré sauf Allah, Seul, sans associé. À Lui la '
        'royauté, à Lui la louange, et Il est capable de toute chose',
  ),
);

/// All counters, in the order shown.
final List<Tasbeeh> tasbeehList = List.unmodifiable([
  Tasbeeh(
    id: 'afterPrayer',
    kind: TasbeehKind.afterPrayer,
    steps: [
      (
        arabic: _subhanAllah.arabic,
        latin: _subhanAllah.latin,
        meaning: _subhanAllah.meaning,
        times: 33,
      ),
      (
        arabic: _alhamdulillah.arabic,
        latin: _alhamdulillah.latin,
        meaning: _alhamdulillah.meaning,
        times: 33,
      ),
      (
        arabic: _allahuAkbar.arabic,
        latin: _allahuAkbar.latin,
        meaning: _allahuAkbar.meaning,
        times: 33,
      ),
      (
        arabic: _tahlil.arabic,
        latin: _tahlil.latin,
        meaning: _tahlil.meaning,
        times: 1,
      ),
    ],
    virtue: (
      ar: 'من قالها دبر كل صلاة غُفرت خطاياه وإن كانت مثل زبد البحر.',
      en:
          'Said after each prayer: sins are forgiven, even if they are like '
          'the foam of the sea.',
      fr:
          'Après chaque prière : les péchés sont pardonnés, même s’ils sont '
          'comme l’écume de la mer.',
    ),
    source: (
      ar: 'مسلم، برقم 597',
      en: 'Sahih Muslim 597',
      fr: 'Sahih Muslim 597',
    ),
    reference: const HadithReference.muslim(597),
  ),
  const Tasbeeh(
    id: 'subhanWaBihamdih',
    name: (
      ar: 'سبحان الله وبحمده',
      en: 'Subhan Allahi wa bihamdih',
      fr: 'Subhan Allahi wa bihamdih',
    ),
    steps: [
      (
        arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        latin: 'Subhan Allahi wa bihamdih',
        meaning: (
          ar: 'تنزيه الله مع حمده',
          en: 'Glory and praise be to Allah',
          fr: 'Gloire et louange à Allah',
        ),
        times: 100,
      ),
    ],
    virtue: (
      ar: 'من قالها في يوم مائة مرة حُطَّت خطاياه وإن كانت مثل زبد البحر.',
      en:
          'A hundred times in a day: sins are wiped away, even if they are '
          'like the foam of the sea.',
      fr:
          'Cent fois par jour : les péchés sont effacés, même s’ils sont comme '
          'l’écume de la mer.',
    ),
    source: (
      ar: 'البخاري، برقم 6405، ومسلم، برقم 2691',
      en: 'Sahih al-Bukhari 6405, Sahih Muslim 2691',
      fr: 'Sahih al-Bukhari 6405, Sahih Muslim 2691',
    ),
    reference: HadithReference.bukhari(6405),
  ),
  Tasbeeh(
    id: 'tahlil',
    isAlsoMorning: true,
    name: (
      ar: 'لا إله إلا الله',
      en: 'La ilaha illa Allah',
      fr: 'La ilaha illa Allah',
    ),
    steps: [
      (
        arabic: _tahlil.arabic,
        latin: _tahlil.latin,
        meaning: _tahlil.meaning,
        times: 100,
      ),
    ],
    virtue: (
      ar:
          'من قالها في يوم مائة مرة كانت له عدل عشر رقاب، وكُتبت له مائة حسنة، '
          'ومُحيت عنه مائة سيئة.',
      en:
          'A hundred times in a day: a reward like freeing ten slaves, a '
          'hundred good deeds written and a hundred bad deeds erased.',
      fr:
          'Cent fois par jour : une récompense semblable à l’affranchissement '
          'de dix esclaves, cent bonnes actions inscrites et cent mauvaises '
          'effacées.',
    ),
    source: (
      ar: 'البخاري، برقم 3293، ومسلم، برقم 2691',
      en: 'Sahih al-Bukhari 3293, Sahih Muslim 2691',
      fr: 'Sahih al-Bukhari 3293, Sahih Muslim 2691',
    ),
    reference: const HadithReference.bukhari(3293),
  ),
  Tasbeeh(
    id: 'subhanAllah',
    name: (ar: 'سبحان الله', en: 'Subhan Allah', fr: 'Subhan Allah'),
    steps: [
      (
        arabic: _subhanAllah.arabic,
        latin: _subhanAllah.latin,
        meaning: _subhanAllah.meaning,
        times: 100,
      ),
    ],
    virtue: (
      ar: 'مائة تسبيحة: يُكتب له ألف حسنة أو يُحط عنه ألف خطيئة.',
      en: 'A hundred times: a thousand good deeds, or a thousand sins erased.',
      fr: 'Cent fois : mille bonnes actions, ou mille péchés effacés.',
    ),
    source: (
      ar: 'مسلم، برقم 2698',
      en: 'Sahih Muslim 2698',
      fr: 'Sahih Muslim 2698',
    ),
    reference: const HadithReference.muslim(2698),
  ),
  const Tasbeeh(
    id: 'istighfar',
    isAlsoMorning: true,
    name: (ar: 'أستغفر الله', en: 'Astaghfiru Allah', fr: 'Astaghfiru Allah'),
    steps: [
      (
        arabic: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
        latin: 'Astaghfiru Allaha wa atubu ilayh',
        meaning: (
          ar: 'طلب المغفرة والتوبة',
          en: 'I ask Allah’s forgiveness and turn to Him in repentance',
          fr: 'Je demande pardon à Allah et je me repens à Lui',
        ),
        times: 100,
      ),
    ],
    virtue: (
      ar:
          'كان النبي ﷺ يستغفر الله ويتوب إليه في اليوم أكثر من سبعين مرة، وفي '
          'رواية مائة مرة.',
      en:
          'The Prophet ﷺ sought forgiveness more than seventy times a day, and '
          'in another narration a hundred times.',
      fr:
          'Le Prophète ﷺ demandait pardon plus de soixante-dix fois par jour, '
          'et cent fois dans une autre version.',
    ),
    source: (
      ar: 'البخاري، برقم 6307، ومسلم، برقم 2702',
      en: 'Sahih al-Bukhari 6307, Sahih Muslim 2702',
      fr: 'Sahih al-Bukhari 6307, Sahih Muslim 2702',
    ),
    reference: HadithReference.bukhari(6307),
  ),
  const Tasbeeh(
    id: 'twoWords',
    name: (
      ar: 'سبحان الله العظيم',
      en: 'Subhan Allahil-‘Azim',
      fr: 'Subhan Allahil-‘Azim',
    ),
    steps: [
      (
        arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
        latin: 'Subhan Allahi wa bihamdih, subhan Allahil-‘Azim',
        meaning: (
          ar: 'كلمتان خفيفتان',
          en: 'Glory and praise be to Allah, glory be to Allah the Almighty',
          fr: 'Gloire et louange à Allah, gloire à Allah l’Immense',
        ),
        times: null,
      ),
    ],
    virtue: (
      ar: 'خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن.',
      en:
          'Light on the tongue, heavy on the Scale, and beloved to the Most '
          'Merciful.',
      fr:
          'Légères sur la langue, lourdes dans la Balance et aimées du Tout '
          'Miséricordieux.',
    ),
    source: (
      ar: 'البخاري، برقم 6406، ومسلم، برقم 2694',
      en: 'Sahih al-Bukhari 6406, Sahih Muslim 2694',
      fr: 'Sahih al-Bukhari 6406, Sahih Muslim 2694',
    ),
    reference: HadithReference.bukhari(6406),
  ),
  const Tasbeeh(
    id: 'fourWords',
    name: (
      ar: 'الكلمات الأربع',
      en: 'The four phrases',
      fr: 'Les quatre paroles',
    ),
    steps: [
      (
        arabic:
            'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلاَ إِلَهَ إِلاَّ '
            'اللَّهُ، وَاللَّهُ أَكْبَرُ',
        latin:
            'Subhan Allah, wal-hamdu lillah, wa la ilaha illa Allah, wallahu '
            'akbar',
        meaning: (
          ar: 'أحب الكلام إلى الله',
          en:
              'Glory be to Allah, praise be to Allah, there is no god but '
              'Allah, and Allah is the Greatest',
          fr:
              'Gloire à Allah, louange à Allah, il n’y a de dieu qu’Allah et '
              'Allah est le Plus Grand',
        ),
        times: null,
      ),
    ],
    virtue: (
      ar: 'أحب الكلام إلى الله أربع، لا يضرك بأيهن بدأت.',
      en:
          'The four words most beloved to Allah. You may begin with any of '
          'them.',
      fr:
          'Les quatre paroles les plus aimées d’Allah. On peut commencer par '
          'n’importe laquelle.',
    ),
    source: (
      ar: 'مسلم، برقم 2137 و2695',
      en: 'Sahih Muslim 2137, 2695',
      fr: 'Sahih Muslim 2137, 2695',
    ),
    reference: HadithReference.muslim(2137),
  ),
  const Tasbeeh(
    id: 'hawqala',
    name: (
      ar: 'لا حول ولا قوة إلا بالله',
      en: 'La hawla wa la quwwata',
      fr: 'La hawla wa la quwwata',
    ),
    steps: [
      (
        arabic: 'لاَ حَوْلَ وَلاَ قُوَّةَ إِلاَّ بِاللَّهِ',
        latin: 'La hawla wa la quwwata illa billah',
        meaning: (
          ar: 'التبرؤ من الحول والقوة إلا بالله',
          en: 'There is no might and no power except by Allah',
          fr: 'Il n’y a de force ni de puissance que par Allah',
        ),
        times: null,
      ),
    ],
    virtue: (
      ar: 'كنز من كنوز الجنة.',
      en: 'A treasure among the treasures of Paradise.',
      fr: 'Un trésor parmi les trésors du Paradis.',
    ),
    source: (
      ar: 'البخاري، برقم 4205، ومسلم، برقم 2704',
      en: 'Sahih al-Bukhari 4205, Sahih Muslim 2704',
      fr: 'Sahih al-Bukhari 4205, Sahih Muslim 2704',
    ),
    reference: HadithReference.bukhari(4205),
  ),
  const Tasbeeh(
    id: 'salawat',
    name: (
      ar: 'الصلاة على النبي ﷺ',
      en: 'Blessings on the Prophet ﷺ',
      fr: 'Prière sur le Prophète ﷺ',
    ),
    steps: [
      (
        arabic:
            'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا '
            'صَلَّيْتَ عَلَى إِبْرَاهِيمَ، وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ '
            'حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ، وَعَلَى آلِ '
            'مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ، وَعَلَى آلِ '
            'إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
        latin:
            'Allahumma salli ‘ala Muhammad, wa ‘ala ali Muhammad, kama '
            'sallayta ‘ala Ibrahim, wa ‘ala ali Ibrahim, innaka Hamidun '
            'Majid. Allahumma barik ‘ala Muhammad, wa ‘ala ali Muhammad, kama '
            'barakta ‘ala Ibrahim, wa ‘ala ali Ibrahim, innaka Hamidun Majid',
        meaning: (
          ar: 'الصلاة على النبي ﷺ',
          en: 'Sending prayers and blessings upon the Prophet ﷺ',
          fr: 'Prière et bénédiction sur le Prophète ﷺ',
        ),
        times: null,
      ),
    ],
    virtue: (
      ar: 'من صلى عليه صلاة واحدة صلى الله عليه بها عشرًا.',
      en: 'For each one, Allah sends ten blessings upon the person.',
      fr: 'Pour chacune, Allah accorde dix bénédictions à la personne.',
    ),
    source: (
      ar: 'اللفظ: البخاري، برقم 3370. الفضل: مسلم، برقم 408',
      en: 'Wording: Sahih al-Bukhari 3370. Reward: Sahih Muslim 408',
      fr: 'Texte : Sahih al-Bukhari 3370. Mérite : Sahih Muslim 408',
    ),
    reference: HadithReference.bukhari(3370),
  ),
  Tasbeeh(
    id: 'beforeSleep',
    kind: TasbeehKind.beforeSleep,
    steps: [
      (
        arabic: _subhanAllah.arabic,
        latin: _subhanAllah.latin,
        meaning: _subhanAllah.meaning,
        times: 33,
      ),
      (
        arabic: _alhamdulillah.arabic,
        latin: _alhamdulillah.latin,
        meaning: _alhamdulillah.meaning,
        times: 33,
      ),
      (
        arabic: _allahuAkbar.arabic,
        latin: _allahuAkbar.latin,
        meaning: _allahuAkbar.meaning,
        times: 34,
      ),
    ],
    virtue: (
      ar: 'علّمها النبي ﷺ عليًّا وفاطمة عند النوم، وقال: خير لكما من خادم.',
      en:
          'The Prophet ﷺ taught this to Ali and Fatimah for bedtime, as better '
          'for them than a servant.',
      fr:
          'Le Prophète ﷺ l’a enseigné à Ali et Fatima pour le coucher, comme '
          'meilleur pour eux qu’un serviteur.',
    ),
    source: (
      ar: 'البخاري، برقم 6318، ومسلم، برقم 2727',
      en: 'Sahih al-Bukhari 6318, Sahih Muslim 2727',
      fr: 'Sahih al-Bukhari 6318, Sahih Muslim 2727',
    ),
    reference: const HadithReference.bukhari(6318),
  ),
]);
