# Data sources

`dart run tool/build_assets.dart` turns these files into `assets/data/*.db`. After rebuilding, raise `AssetDatabases._version` in `lib/core/data/databases.dart` so installed apps replace their copy.

| File | Origin | License |
|---|---|---|
| `quran-uthmani.txt` | tanzil.net, Uthmani 1.1 with pause marks, sajdah, rub-el-hizb and tatweel | CC BY 3.0, verbatim copies only |
| `quran-simple-clean.txt` | tanzil.net, Simple Clean. Search index only, never displayed | CC BY 3.0 |
| `quran-data.xml` | tanzil.net metadata 1.0 | CC BY 3.0 |
| `quranenc/*.sqlite` | quranenc.com: `english_saheeh` 1.1.2 (Noor International Center), `arabic_moyassar` 1.0.1, `arabic_mokhtasar` 1.0.0. Look there for new versions before a release, and change the version in `QuranMeaning`, the credits and `assets/licenses/quranenc.txt` | Free to publish unchanged, with publisher, source and version named |
| `cities15000.txt` | geonames.org | CC BY 4.0 |
| `city-names-ar.txt` | Written for this app: Arabic names of cities where GeoNames has none or a wrong one. Not reviewed by a second person | Ours |
| `athkar/seen-*.json` | github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB | MIT |
| `athkar/hisn.json` | `muslim_data_flutter` 1.5.0 on pub.dev, Hisn al-Muslim, exported from its database | Apache 2.0 |
| `athkar/additions.json` | Collected for this app from sunnah.com, dorar.net and the Quran file above, with English of our own | Ours |
| `athkar/transliterations.json` | The sound of the daily athkar in Latin letters, in the spelling of the counters. Written for this app. Not reviewed by a second person | Ours |
| `athkar/references.json` | For every text from a hadith: a page to read it on (sunnah.com or dorar.net), its grade and who gave it. Collected for this app | Ours |
| `athkar/rewards.json` | The reward that the linked hadith states, for athkar whose source here leaves it out. Short texts of our own, by the id of the text. Written for this app. Not reviewed by a second person | Ours |
| `athkar/second-copy.json` | github.com/asellam/HisnElMuslim, typed from the printed book. Repeat counts and checking only | MIT |
| `athkar/witness.json` | github.com/rn0x/Adhkar-json | **None stated** |

`second-copy.json` and `witness.json` are independent copies of Hisn al-Muslim. The builder compares every library text with them and reports differences. `witness.json` has no license, so nothing from it goes into the app and it is listed in `.gitignore`. Download it again to repeat the full check, or run the builder without it.

`athkar/additions.json` replaces chapter 25, the athkar after prayer, and adds chapters 134 to 136. Its Arabic was compared with sunnah.com, except for the few texts of narrations found there only under another number or not at all: Muslim 709, 2654 and 592, al-Bukhari 6347 and at-Tabarani 20/355. Those were compared with search results and dorar.net. No scholar has reviewed it.

`athkar/authenticity.json` lists the texts that are left out or shortened, with the reason for each. The builder applies it.

`athkar/references.json` goes by the id of the text, the number the app stores with its counters. The builder stops when a text that is not from the Quran has no entry, or an entry no text. A hadith in al-Bukhari or Muslim counts as sahih by their books. For all others the grade is al-Albani's, or that of the scholar named; "hasan sahih" is shown as hasan. 201 of the 315 texts were matched with the hadith by their words, the others were read one by one. The numbers are those of the linked pages, which differ by one or two from the printed numbers in the source notes. No scholar has reviewed them.

Last check: 223 of 229 library texts matched another copy letter for letter. The other six (74, 139, 153, 180, 215, 286) were compared by hand. They differ only in instructions, honorifics and notes around the supplication, or were shortened on purpose.
