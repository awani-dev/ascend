# Plan: exact times, sources, images and the calendar

27 December 2026. Four features asked for in one message. Each is built, tested
and committed on its own, in this order, because the later ones use the earlier.
Decisions go to `PLAN.md` from 181 on.

Rules for all four: no `INTERNET` permission, no new dependency, every text in
13 languages, settings saved before still load, stored names never change.

## 1. Prayer times

**How it was checked.** For each official timetable, the height of the sun at
every printed time was calculated with NOAA's equations. That shows the angle and
the margin an authority really uses, whatever a guide says about it.

| Authority | What its table shows | The app before |
|---|---|---|
| Diyanet, Istanbul 2027 | 18° and 17°, margins −7, +5, +4, +7 | the same |
| MUIS, Singapore 2026 | 20° and 18°, rounded up | the same |
| JAKIM, Malaysia 2026, two zones | 18° and 18°, margins 1 to 2 minutes | no method. It suggested Singapore: Fajr 8 minutes early |
| Kemenag, Jakarta 2026 | 20° and 18°, margins −3, +3, +2, +3, +2 | no margins: up to 3 minutes early |
| Ministry, Algeria, Ramadan 2026 | Fajr 18°, Maghrib 3 minutes after sunset, rounded up | Maghrib up to 4 minutes early |
| Tunis, Ramadan 2026 | Fajr 18°, Maghrib 2 minutes after sunset | Maghrib 2 minutes early |
| Kazakhstan 2026, four places | 15° and 15°, 3 minutes, or 5 from 48° north, Hanafi Asr | no method |
| Bosnia 2026, Sarajevo | 18° and 16°, margins −6, +1, 0, +6 | no method |

**Errors found**

1. *The date line.* The library puts noon into the UTC day it is given. In Tonga,
   Samoa, the Chatham Islands and Kiribati, and in Fiji in autumn, that is
   another day on the calendar: all times stood one day off.
2. *Ramadan.* Umm al-Qura prays Isha 120 minutes after Maghrib in Ramadan, not 90.
3. *High latitudes.* Above 48° the app cut dawn to a seventh of the night, also
   in months when dawn can be seen. In Berlin on 15 April, Fajr showed 46 minutes
   after true dawn, and after the Fajr of the official calendar.
4. *Shortest polar days.* Tromsø had no times on 43 days of the year and Rovaniemi
   on 18, because Asr was rounded to a minute outside noon or sunset.

**Steps**

1. Tests from the official tables first. They must fail where the table above
   says so.
2. Correct the date line, Ramadan, the margins and the suggestions by country.
3. Add Malaysia, Kazakhstan, Bosnia, and *Own angles* for every other mosque.
4. Automatic above 48°: a fifth of the night. It never replaces a dawn that ends
   in time, and stays within 12 minutes of Diyanet's calendar for Berlin all year.

**Not done:** height above the sea (official tables do not use it), and official
tables of Morocco, Jordan, Egypt and Brunei, which could not be read.

## 2. Sources and badges

- Everything from a hadith gets two things beside its source: a badge with the
  grading and who gave it, and a link that opens the hadith in the browser.
- The gradings are not guessed. Each text is looked up in an open database that
  names the scholar for each grading (public domain), and its words are compared
  with the words of the app. The result is a file in `tool/sources/athkar`, and the
  builder refuses a text without an entry.
- Al-Bukhari and Muslim count as sahih. Otherwise al-Albani's grading is shown,
  because the library follows him. Where nothing is known, the badge says so.
- Reached: the athkar, the counters, the hadiths in Zad, and the notes on fasting
  and forbidden times.
- One new call to the phone, `openLink`. Only `https` links from the app's own data.

## 3. An image of a text

- A sheet with a live preview, from every place that shares a text today: verse,
  dhikr, counter and hadith.
- Choices: background colour, shape (square, portrait, story), with or without the
  translation. The text shrinks to fit, and the source always stays on the image.
- Drawn by Flutter itself, so all fonts and languages work. *Share* goes through
  one new call to the phone, `shareFile`. *Save* uses the file picker that the
  backup uses.

## 4. The calendar of a period

- A sheet from the page of the month: this month, next month, Ramadan, this year,
  or any period up to a year.
- Two files: a PDF to print, one page for each month, and an ICS file for the
  phone's own calendar.
- The PDF holds pictures of pages drawn by Flutter, so that it needs no PDF package
  and shows all scripts. The ICS file is text, with UTC times.
