# Ascend: suggestions

Phase 7 of the production-quality work, 24 December 2026. **Ideas only. Nothing
here has been built.** Each gap was checked in the code first, so none of these
is in the app already.

- **Effort:** S is one work step with its tests, M is several, L is a project of
  its own or depends on other people.
- Effort and value are my judgement. There are no usage numbers, because Ascend
  collects none.
- All of them keep the app offline and without an account, and none adds a
  package to the app itself. Religious content comes in only with a named source
  and a license that allows it.

## The ranking

| # | Idea | Solves | Effort |
|---|---|---|---|
| **1** | **Automatic backup to a folder you choose** | A lost phone takes everything with it | M |
| **2** | **Evening check before the morning alarm** | A muted alarm is noticed only when it is too late | M |
| **3** | **Iqama: a reminder, and fixed clock times** | The app knows the iqama but does not tell you | M |
| 4 | Translations read by native speakers | Texts that nobody has checked | S, plus readers |
| 5 | Tests for the native alarm code | The part that rings has no automated tests | M |
| 6 | Hide the verse, to test your memory | The reader cannot help with memorizing | S |
| 7 | Saved places | Only one place at a time | M |
| 8 | A reminder of its own for Friday prayer | Friday is treated like any Dhuhr | M |
| 9 | Share the times of a month | Only a single day can be shared | S |
| 10 | The first iPhone version | The iOS code has never been compiled | L |
| 11 | Pause reminders for a while | A meeting needs several taps, before and after | M |
| 12 | Meanings of the Quran in your language | Most of the languages have no translation to read | L |
| 13 | Missed fasts to make up | After Ramadan the number is kept in one's head | S |

## My top 3

1. **Automatic backup**, because it guards against the largest loss that is
   still possible. Google's backup is off, as you decided, so the only copy
   besides the phone is the one that somebody remembers to make.
2. **Evening check**, because it protects the main promise of the app: the alarm
   for Fajr rings.
3. **Iqama reminder**, because everything it needs is there already, and it is
   useful several times a day to anyone who prays at a mosque.

---

## 1. Automatic backup to a folder you choose

- **Problem:** a backup is made only by hand. If the phone is lost or broken,
  alarms, fasting plan, bookmarks, reading place and counts since the last one
  are gone.
- **Value:** high, for everyone. Choose a folder once, and Ascend writes a fresh
  copy there, for example every week, keeps the last few, and shows the date of
  the last one.
- **Effort:** M. The backup file and the background work exist. New are the
  choice of the folder and writing to it, in native code.
- **Risks:** the file holds your location and is not encrypted. If another app
  uploads that folder, the file leaves the phone, so the page has to say this. A
  folder that was moved or deleted must lead to a visible message and never fail
  in silence. A copy on the same phone does not help if the phone is lost: it
  helps with a memory card, a synced folder or a copy on a computer.
- **Dependencies:** no permission is needed on Android, but the top of the
  storage and the Download folder cannot be chosen
  ([Android](https://developer.android.com/training/data-storage/shared/documents-files)).
  iPhone needs its own solution.

## 2. Evening check before the morning alarm

- **Problem:** Ascend warns when the alarm volume is low, alarms are silenced or
  a permission is missing, but only while the app is open. Whoever turns the
  volume down at night finds out in the morning.
- **Value:** high. One notification in the evening, only if something would keep
  the next alarm from ringing, with a button to fix it. If all is well, nothing
  appears.
- **Effort:** M. The checks exist, but only for the open app. They have to run
  from a planned time as well.
- **Risks:** a warning too many would be switched off soon, so it may appear once
  per evening at most. What changes after the check stays unnoticed. If the phone
  blocks all notifications, this one is blocked too.
- **Dependencies:** Android only. iPhone does not tell an app about its volume in
  the same way, which would have to be looked into.

## 3. Iqama: a reminder, and fixed clock times

- **Problem:** the iqama can only be set as minutes after the adhan, and it is
  only shown. Many mosques pray at a fixed clock time, such as Isha at 21:00,
  and what one wants to know is when to leave.
- **Value:** high for those who pray at a mosque. "10 minutes before the iqama"
  as one more reminder, and for each prayer either minutes after the adhan or a
  clock time.
- **Effort:** M. Planner, home and Do Not Disturb already use the iqama.
- **Risks:** a fixed time can fall before the adhan when the seasons change. The
  app has to notice this and say so. More reminders use up more of the 60 that an
  iPhone can hold.
- **Dependencies:** the saved setting gets a second form. Old settings and
  backups must still load.

## 4. Translations read by native speakers

- **Problem:** the ten languages added last were never reviewed, and about 150
  texts in each of the 12 translations are new since version `4caff13`.
- **Value:** high for everyone who does not use English. A wrong word in a
  prayer app costs trust.
- **Effort:** S for the app, since `TRANSLATIONS.md` is ready to hand out. The
  work is finding people. Arabic, French, Urdu and Indonesian first.
- **Risks:** two readers may prefer different religious terms. One person should
  decide for each language.
- **Dependencies:** native speakers. `TRANSLATIONS.md` holds the recent texts
  only. For the ten languages a list of all texts would be needed as well, and a
  script can make it.

## 5. Tests for the native alarm code

- **Problem:** the 409 tests cover the Dart side. The Kotlin code that rings,
  snoozes, restores alarms after a restart and reports missed ones has none.
- **Value:** invisible, but it protects the most important function with every
  later change.
- **Effort:** M. Storage, snoozing and missed alarms first, since they need the
  least of Android.
- **Risks:** few. Some code has to be taken apart so that it can be tested,
  without changing what it does.
- **Dependencies:** a test library for the development build only. I would ask
  before downloading it.

## 6. Hide the verse, to test your memory

- **Problem:** a reading can be named "Memorizing", but the reader always shows
  the whole verse.
- **Value:** medium to high for those who memorize. The verse is covered, a tap
  uncovers it, and swiping goes to the next one.
- **Effort:** S, as a choice within the reader.
- **Risks:** covered verses must not count as read before they are uncovered. No
  text changes. I would leave out any score.
- **Dependencies:** none.

## 7. Saved places

- **Problem:** Ascend knows one place. Whoever moves between two cities, or wants
  to know when the family abroad prays, has to search each time.
- **Value:** medium. Save a few places and switch with two taps.
- **Effort:** M. Settings, backup and the location page change.
- **Risks:** it has to stay clear which place the alarms follow. I would let only
  one place be active and have the others for switching.
- **Dependencies:** none.

## 8. A reminder of its own for Friday prayer

- **Problem:** reminders can be set per prayer but not per day of the week. For
  Friday one often needs more time to get ready. A weekly alarm before Dhuhr
  works today, but few will think of it, and it rings instead of reminding.
- **Value:** medium. A row "Friday prayer" below the prayers, with its own times
  before it and, if wanted, the time at which the mosque begins.
- **Effort:** M.
- **Risks:** on Fridays it has to take the place of the Dhuhr reminder, or there
  would be two. It must be off or equal to Dhuhr at first, so that nothing
  changes for anyone.
- **Dependencies:** goes well with 3, because both need a clock time.

## 9. Share the times of a month

- **Problem:** the times of a day can be shared, but not those of the month that
  the app shows as a table.
- **Value:** medium. For the family, a noticeboard or someone without the app.
- **Effort:** S as text. A page to print would be M.
- **Risks:** shared times are calculated and may differ from those of the mosque.
  Place and method belong on the sheet.
- **Dependencies:** none for text.

## 10. The first iPhone version

- **Problem:** the iOS code was written with care but has never been compiled or
  started.
- **Value:** high, if you want to publish there. None otherwise.
- **Effort:** L. Building, repairing, then the whole checklist on a real iPhone.
- **Risks:** nobody can say how much has to be repaired. Alarms that ring like
  real ones need iOS 26 or later.
- **Dependencies:** a Mac with Xcode, an iPhone and an Apple developer account.

## 11. Pause reminders for a while

- **Problem:** quiet hours repeat every day. For a single meeting one has to turn
  reminders off and must remember to turn them on again.
- **Value:** medium. "Quiet for 1 hour" or "until the next prayer", which ends by
  itself. On Android also as a button in the quick settings.
- **Effort:** M.
- **Risks:** a pause must be plainly visible on home. Alarms still ring, and the
  text has to say so.
- **Dependencies:** native code. From Android 13 on the app may offer to add the
  button ([Android](https://developer.android.com/develop/ui/views/quicksettings-tiles)).

## 12. Meanings of the Quran in your language

- **Problem:** the Quran is there in Arabic only, although the app speaks twelve
  other languages.
- **Value:** very high for readers who do not know Arabic. It ranks low only
  because it depends on others.
- **Effort:** L. The reader needs little. Finding, checking and licensing each
  translation needs a lot.
- **Risks:** the authenticity of the content. A translation must come unchanged
  from its publisher, with the name of the translator. No machine translation,
  ever. The app grows with each language.
- **Dependencies:** written permission from the publishers. No translation was
  found whose license clearly allows it (item 7 in `PLAN.md`). You would have to
  ask them, and I can draft the letter.

## 13. Missed fasts to make up

- **Problem:** whoever could not fast some days of Ramadan has to remember how
  many are left.
- **Value:** medium, and high in the months before the next Ramadan. One number
  that you set yourself and that goes down when you make up a day.
- **Effort:** S.
- **Risks:** it comes close to the **prayer tracking that you had removed**. That
  is why it is last. I would build it only as a number that you enter yourself,
  without a history, a streak or a reminder.
- **Dependencies:** none. It would have to be part of the backup.

---

## Considered and left out

| Idea | Why not |
|---|---|
| Prayer tracking, a Mawlid date, a list of the next rings, bundled adhan recordings | You removed or cancelled them |
| Recitation of the Quran | Recordings of the whole Quran are far too large to include, and a download would need the internet permission |
| Times published by mosques, a map of mosques, a community | Need the internet or an account |
| Shortened and combined prayers while travelling | The schools differ, so the app would have to give a ruling |
| Changes to the Qibla page | You asked me to leave it alone. Two points are open there: it offers no button when no city is chosen (M19 in `AUDIT.md`), and in Russian at double text size something does not fit |
