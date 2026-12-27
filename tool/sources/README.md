# Data sources

`dart run tool/build_assets.dart` turns these files into `assets/data/*.db`. After rebuilding, raise `AssetDatabases._version` in `lib/core/data/databases.dart` so installed apps replace their copy.

| File | Origin | License |
|---|---|---|
| `quran-uthmani.txt` | tanzil.net, Uthmani 1.1 with pause marks, sajdah, rub-el-hizb and tatweel | CC BY 3.0, verbatim copies only |
| `quran-simple-clean.txt` | tanzil.net, Simple Clean. Search index only, never displayed | CC BY 3.0 |
| `quran-data.xml` | tanzil.net metadata 1.0 | CC BY 3.0 |
| `cities15000.txt` | geonames.org | CC BY 4.0 |
| `city-names-ar.txt` | Written for this app: Arabic names of cities where GeoNames has none or a wrong one. Not reviewed by a second person | Ours |
| `athkar/seen-*.json` | github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB | MIT |
| `athkar/hisn.json` | `muslim_data_flutter` 1.5.0 on pub.dev, Hisn al-Muslim, exported from its database | Apache 2.0 |
| `athkar/additions.json` | Collected for this app from sunnah.com, dorar.net and the Quran file above, with English of our own | Ours |
| `athkar/second-copy.json` | github.com/asellam/HisnElMuslim, typed from the printed book. Repeat counts and checking only | MIT |
| `athkar/witness.json` | github.com/rn0x/Adhkar-json | **None stated** |

`second-copy.json` and `witness.json` are independent copies of Hisn al-Muslim. The builder compares every library text with them and reports differences. `witness.json` has no license, so nothing from it goes into the app and it is listed in `.gitignore`. Download it again to repeat the full check, or run the builder without it.

`athkar/additions.json` replaces chapter 25, the athkar after prayer, and adds chapters 134 to 136. Its Arabic was compared with sunnah.com, except for the few texts of narrations found there only under another number or not at all: Muslim 709, 2654 and 592, al-Bukhari 6347 and at-Tabarani 20/355. Those were compared with search results and dorar.net. No scholar has reviewed it.

`athkar/authenticity.json` lists the texts that are left out or shortened, with the reason for each. The builder applies it.

Last check: 232 of 238 library texts matched another copy letter for letter. The other six (74, 139, 153, 180, 215, 286) were compared by hand. They differ only in instructions, honorifics and notes around the supplication, or were shortened on purpose.
