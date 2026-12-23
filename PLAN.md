# Ascend plan and decision log

Offline Islamic prayer companion for Android and iOS. Versions below were checked on pub.dev on 22 December 2026.

## Architecture

Feature-first Clean Architecture. Inside each feature, `presentation → domain ← data`; domain code is pure Dart and imports no Flutter or plugin code.

- `lib/core`: `Result`/`Failure`, `Clock`, zones, formatting, theme, and `AppServices`, the one composition root. The UI isolate and the background isolate both build it.
- `lib/features/*`: `domain`, `data`, `presentation`.
- `lib/platform`: Dart wrappers that hide the native bridge behind domain interfaces.
- `packages/ascend_native`: our Kotlin and Swift, exposed through one Pigeon definition.

Everything that can change a schedule (app open, settings, location, boot, clock change, periodic background work) ends in one use case, `RescheduleEverything`. It builds a complete `SchedulePlan` and hands it to the native side, which replaces whatever was registered. There are no partial updates to get out of step.

### How things fire

| | Android | iOS |
|---|---|---|
| Reminders | `AlarmManager` exact alarms | Pre-scheduled local notifications, at most 60 of the 64 slots |
| Alarms | `setAlarmClock`, ringing foreground service, full-screen activity | AlarmKit on iOS 26+, notification chain before that |
| Countdown | Foreground service with a native chronometer | Live Activity and WidgetKit |
| Self-healing | WorkManager every 8 h; boot, clock, zone and update receivers | `BGAppRefreshTask`, app open |

WorkManager never fires a notification. It only re-plans.

## Package choices

| Need | Choice | Why |
|---|---|---|
| Prayer times | `adhan_dart` 2.0.2 | 22 methods, including all in the brief; no runtime dependencies; behind `PrayerTimesCalculator` |
| UI | `material_ui` 1.14.0, `dynamic_color` 2.1.0 | Official packages |
| State, routing | `flutter_riverpod` 3.5.0, `go_router` 18.2.1 | One state solution throughout |
| Storage | `sqlite3` 3.9.3, `shared_preferences` 2.5.6 | See decision 3 |
| Hijri | `hijri_core` 1.1.0 | Umm al-Qura table 1318–1500 AH, no dependencies; behind `HijriCalendarService` and cross-checked in tests |
| Zones | `timezone` 0.11.2, `flutter_timezone` 5.1.1 | Bundled IANA data |
| Location | `geolocator` 14.2.0 | Foreground only |
| Bridge | `pigeon` 31.1.0 | Typed Dart, Kotlin and Swift |
| Files, version | `file_picker` 13.6.3, `path_provider` 2.1.7, `package_info_plus` 10.2.2 | |
| Lints | `very_good_analysis` 11.1.0 | Strict |

## Decisions

1. **Project path.** The project is in a folder with a short path. Long paths are disabled on this PC, and Android builds under a deep folder exceed the 260-character limit.
2. **One native plugin instead of six packages.** `flutter_local_notifications`, `workmanager`, `alarm`/`alarm_plus`, `live_activities`, `permission_handler` and a wakelock package were evaluated. The brief needs a countdown foreground service, a ringing service with a full-screen activity, AlarmKit, Live Activities and widgets that all read the *same* plan, plus receivers that work before Dart starts. That code is native whichever packages are used. Keeping it in one plugin gives one plan format, one set of permissions and no overlapping receivers. The cost is that we maintain it.
3. **`sqlite3` directly instead of `drift`.** The app has three read-only asset databases and three small user tables. Hand-written queries behind repositories are shorter than the generated layer and need no `build_runner`.
4. **Settings are one versioned JSON document**, so save, export, import and reset share a single code path.
5. **Quran text** is Tanzil Uthmani 1.1 with pause marks, sajdah and rub-el-hizb signs, stored byte for byte (CC BY 3.0). The asset builder fails if the stored text differs from the source. Search uses Tanzil's separate simple text. No page-style Mushaf mode: the text source has no page-accurate glyph layout.
6. **Athkar.** Morning and evening come from Seen-Arabic's database (MIT). The library is Hisn al-Muslim (133 chapters, 130 after the audit in item 32) from `muslim_data_flutter` (Apache 2.0). The `azkar` package was tried first, but it holds only 47 chapters. The builder cross-checks every text against two independent copies that are not shipped.
7. **No Quran translation.** No translation was found whose license clearly allows bundling, so the optional layer was left out.
8. **French athkar translations are not shipped** for the same reason. French users see the Arabic text with the English translation.
9. **High-latitude rule** in automatic mode applies above 48° north *or south*. The library's own automatic rule looks at the north only.
10. **Foreground service types.** The countdown uses `specialUse`: no standard type describes a continuous local countdown. Ringing uses `systemExempted`, allowed for apps holding exact-alarm permission.
11. **Adhan follows silent mode and Do Not Disturb; alarms do not.** A full adhan in a silent meeting is unwelcome, while an alarm must ring.
12. **Dismiss challenges are Android only.** AlarmKit and iOS notifications always show the system's own stop button.
13. **Swiping away the countdown** brings it back while the setting is on. The setting says so.
14. **Repeat days** match the local date on which an alarm rings, not the date of its prayer.
15. **White Days** exclude 13 Dhu al-Hijjah, a day of Tashriq when fasting is not kept.
16. **Dubai's Asr.** `adhan_dart` 2.0.2 adds three minutes. The upstream Adhan library has corrected this to one, and the official 2026 timetable agrees, so the calculator overrides it.
17. **No network, enforced.** The release manifest removes `INTERNET` explicitly, so a dependency cannot add it.
18. **Prayer tracking was removed** at the user's request. Database version 2 drops its table. The reminder after a prayer now gives the prayer's time instead of asking whether it was prayed.
19. **Fasting pill.** It is a card right under the sky and asks with two buttons of the same size, one tap to answer. After a yes it shows the time left over a line from Fajr to Maghrib, with a dot where the day is now. After a no it shrinks to a small button beside the Hijri date. Only the latest answer is kept, with its date, so each day starts unanswered. The pill asks on every day, including Eid: the calculated date can be a day off from the local one, and hiding the pill could take it away on the last day of Ramadan.
20. **Bells** mute one prayer on one day. Once today's prayer has passed, its bell mutes tomorrow's, and a message names the day.
21. **Motion** is defined in `lib/core/motion.dart`. All of it is skipped when the system asks for reduced motion.
22. **Mawlid is not listed** among the holidays, at the user's request.
23. **Next holidays appear at once.** The search skips days that cannot hold an event, the result is kept, and the cards have no entrance animation.
24. **Notification text** has the system's own sizes. See 62.
25. **Shared look.** Every page uses the pieces in `lib/core/ui.dart` and the theme: rounded cards, icon badges and value pills on standard Material components. A [SettingsHeading] starts a new card.
26. **Fasting reminders.** Suhoor reminders follow the user's usual days, never Eid or Tashriq. Iftar reminders need a yes for that day, except in Ramadan, where fasting is assumed until the user answers no. At Maghrib the prayer reminder itself announces iftar, so there are never two at once.
27. **Notification and widget options.** Dart sends colours, choices and the widget's sizes with the plan as `NativeStyle`. Settings and plans saved by older versions have no such fields and fall back to defaults, so an update never loses settings or alarms. The options are Android only: iOS draws both in its own style.
28. **Alarm schedules.** An alarm has a time (a prayer, Duha, midnight, the last third, or the clock) and a repeat rule: once, weekly or every N weeks, every N days, days of a Gregorian or Hijri month, or chosen dates. Weekly alarms can have a time for each day. "Every N weeks" counts calendar weeks from the start date. The next ring is always planned, even when it is months away. An alarm that could never ring cannot be saved. Alarms saved by older versions load as weekly.
29. **Duha** starts 15 minutes after sunrise and ends 10 minutes before the sun's highest point. Scholars give slightly different margins. It follows the sun, so the user's own correction to Dhuhr does not extend it.
30. **Reminders for sunrise, Duha, midnight and the last third** are off until turned on, never play the adhan, and their bells apply to every day.
31. **Sun countdown.** The main card shows the sun between sunrise and Maghrib, and the moon at night, where it stands at that moment. Dots mark the prayers. It stays still when reduced motion is on. The sky keeps its colours with every accent.
32. **Athkar audit.** `tool/sources/athkar/authenticity.json` lists 15 texts left out and 5 shortened, each with its reason: a chain graded weak, a number that is not established, or words that are not from the Prophet. The builder applies it and fails if an entry no longer matches. Gradings came from the sources' notes, search results and general knowledge. The hadith pages themselves could not be opened, so a knowledgeable person should review the texts before publishing.
33. **Tasbeeh** has only texts reported by al-Bukhari or Muslim, with the reference shown. A count is shown only where the narration gives one. Elsewhere the user can set a personal goal, and the page says that no number is narrated. Counts start again each day.
34. **Icon.** The sun rising in the arch of a mihrab, before a dawn sky: prayer, time and ascent in two shapes, in the colours of the home screen. It replaces a white arrowhead on black. Android has separate background, foreground and single-colour layers inside the safe zone. iOS has default, dark and tinted versions at 1024 px, from which Xcode makes the rest. The notification icon is the same shape.
35. **Vibration while counting.** Four pulses: light for a count, softer for undo, restart and switching, strong at the end of a phrase, double at the end of a round. The rules are plain Dart (`haptics.dart`); the plugin only plays them. Android uses the motor's built-in primitives where it has them, then amplitude, then duration. Since decision 39 the system touch vibration setting counts only if the user asks for that. Silent mode stops the pulses, vibrate mode does not. iOS applies its own setting. Pulses closer than 45 ms are dropped, never queued; the count itself is never dropped. The settings cover counting only, not the Qibla, sun or fasting ticks.
36. **Tasbeeh counter.** The words have the page. Under them, one low card holds the number and its target, undo, start again, a line with one part for each phrase, and the total of the day. Rings and a star were tried and took too much room. The number swells a little with each count. A swipe, or a tap on the title, switches the dhikr on the same page, and the whole page counts, as in the athkar reader. A switch makes that dhikr the one on home, where a card shows its progress and opens the counter. Counting on that card was tried and removed at the user's request. No prayer beads are drawn. Transliterations are plain Latin letters, the same in English and French, and need the same review as the texts.
37. **Settings version 2.** Small, medium and large text became sizes in sp, and the vibration switch gained a strength. `settings_migration.dart` turns version 1 into version 2 with the sizes the presets stood for, on the phone and for imported files. Choices with no middle, such as theme and method, stay as lists. Volumes are shares of the phone's own and Android only; the alarm volume stops at 20%, so an alarm cannot be silenced by accident.
38. **Fonts.** All are under the SIL Open Font License and unmodified. They are not subset, because some licenses reserve the font name for unmodified files. A test reads each font's character table. The Quran list has only fonts with every sign of the Uthmani text. Cairo, Markazi Text, Tajawal and Aref Ruqaa lack Quran signs quoted in some athkar, so those texts use Amiri as a whole, because letters of two fonts would not join. Verse numbers are always drawn in Amiri Quran, since another font may place the number beside its sign. Reem Kufi was tried and left out: its vowel marks run into the letters. Tajawal and Noto Kufi Arabic also draw menus, so Arabic and Latin text can share one font.
39. **Counting vibrates even where touch vibration is off.** Many phones ship with touch vibration off, and Android then drops every pulse marked as touch, with no error, so counting seemed broken. Counting has its own switch in Ascend, so its pulses are marked as media. `Follow the phone's touch vibration` brings back the old behaviour. Silent mode still stops them.
40. **Vibration of reminders.** Off, short, normal, long or pulsing, for each rule and for fasting, plus a delivery that vibrates without a sound. Android fixes sound and vibration when a channel is created, so each pair has its own channel, and the older channels are deleted. Existing reminders become `normal`. Android only, because iOS decides this itself.
41. **Do Not Disturb during prayer.** Off by default, Android only, and it needs access that only the user can grant. It starts at the iqama where one is set, else a chosen time after the adhan; on Friday it starts with Dhuhr to cover the sermon. The windows are part of the stored plan and are switched by AlarmManager. Ascend never touches Do Not Disturb that the user turned on, and does not turn it on again for a prayer after the user ends it.
42. **Quran reading.** The bar leaves when reading on and returns when scrolling back or tapping beside the text; screen readers keep it. Verses flow or stand below each other, on the app's colours, sepia or night. Copying gives the published text unchanged with its source. The page can move by page number or juz.
43. **Athkar icon.** Two open hands, one line each, drawn in `drawn_icons.dart`, because Material has no such icon and a heart says nothing about athkar.
44. **One icon style.** Every icon is outlined, and a test keeps it so. The navigation bar does not swap to filled icons; the marker behind the icon and the label show the open page. Drawn icons have the line weight of the Material ones.
45. **Time until an alarm rings.** Each alarm, and the editor, says how long is left, to the minute. A list of later rings was tried and removed at the user's request.
46. **Compass accuracy.** Android measures from magnetic north and the Qibla is from true north, so headings are corrected with Android's World Magnetic Model for the chosen place. The grade is the worst of three signs: the phone's own error estimate, the magnetometer's calibration, and a field too weak or strong to be the Earth's. With low accuracy the page never says that the user faces the Qibla, and does not buzz.
47. **Vibrate only.** One switch makes every reminder vibrate instead of sounding. It sits above the choice of each prayer and leaves it untouched, so turning it off brings the sounds back. Alarms are not affected. Android only.
48. **Navigation.** Prayers are in the middle, where either thumb reaches, with reading on one side and alarms and settings on the other. Back returns to the prayers before leaving the app. The icon of a page moves once when it opens, at the user's animation speed, and not at all with reduced motion.
49. **Notification design.** Replaced by 62. Two rules remain: a reminder in advance disappears when its time comes, and there is no progress bar, because Android does not move one by itself and it would be wrong between updates.
50. **Verse by verse.** Reading opens with one verse to a page; a swipe brings the next. A verse longer than the page scrolls first, then turns when pulled past its end. Running text and the verse list remain as choices. The saved choice moved to a new key, so everyone starts with the new way once.
51. **Reading goal.** A daily number of verses, a streak of days, a star that fills for each finished surah, and progress through the whole Quran. A verse counts once a day, and only after staying in view for a moment that grows with its length, so that flicking gains nothing. A day that reached its goal keeps it when the goal changes. There are no points, rankings, promises of reward or lost-streak warnings: reading is worship, and the numbers stay on the phone. A goal of 0 removes all of it.
52. **Compass speed.** The sensor is read about 50 times a second instead of 16. The dial moves towards the latest heading on every frame and repaints alone, and the page around it is built again only when the accuracy or the answer changes. Facing the Qibla begins within 4 degrees and ends beyond 7, so it does not flicker, and its buzz uses Ascend's own vibration, since touch vibration is off on many phones.
53. **Name.** The app is called Ascend, and so are the project, its packages, the application id `app.ascend` and the internal keys. Versions before this one used another id, so phones treat them as a separate app whose alarms and settings do not carry over.
54. **Compass design.** The page answers four questions, one part each. Which way: a beam from the user to the Kaaba on the rim. How far: large degrees with "to your right" or "to your left", and an arc on the rim that shortens. Am I there: the Kaaba sits in the frame at the top, the dial fills, and the phone buzzes. Can I trust it: the beam is as wide as the likely error, with the grade under the dial. An unreliable direction is hidden, and a phone moving in a figure of eight takes its place. Android's direction sensor answers before the magnetometer, so the first heading waits for it, half a second at most, and everything appears together. Screen readers hear the turn in steps of 15 degrees.
55. **Opening the compass.** The dial is drawn with the page, and the direction, words and accuracy fade in together when the sensor speaks. The sensor is woken when a finger touches the compass button, not when the page opens, and sleeps again after two seconds if the page never comes. A low grade in the first 0.6 seconds is not believed, since a waking sensor may doubt itself.
56. **Where the sky shows.** At the user's request, the living sky is at the top of home, on the morning and evening athkar, and on alarms, each under the sky it will ring in. Prayer rows, the month table, fasting and the first-time setup have outlined icons instead: half suns with an arrow for sunrise and Maghrib, a sun on the way up or down for Duha and Asr, and moons for the night, with a star at midnight and low over the land in the last third. Material has no such set, so they are drawn in `drawn_icons.dart`. The current prayer uses the theme's colours. The moon keeps its night background, since it shows the real phase.
57. **Status bar.** It leaves when a page scrolls down and returns when it scrolls up, on another page, or on reopening the app. In the Quran it follows the reader's own bar. Pages keep its room, so nothing jumps, and the text passes behind it. Pages with a fixed bar of their own keep the clock. A screen reader keeps it everywhere. Android ignores Flutter's own calls from version 16, so the plugin does it. The system navigation bar stays, because hiding it would make going back or home take two swipes.
58. **Monochrome is an accent.** At the user's request it is one of the accent colours, black on light pages and white on dark ones, and no longer a switch above them. Pictures, the sky and notifications keep their colours. Settings version 3 turns the old switch into this accent.
59. **Back to the top.** An arrow appears on the Quran and athkar pages after scrolling down, and in a long dhikr. In the Quran reader, which has no top, it goes to the start of the surah being read, and a short message offers the way back.
60. **Athkar resume.** A list opens at its first unfinished dhikr, and at the beginning when all are done or the day has reset.
61. **Month table.** It follows the Gregorian or the Hijri month, and every day shows both dates. A new card with its own column names begins where the other calendar starts a month, so no header has to stick. Columns fit the longest name and time, and scroll sideways only with large text.
62. **Notification choices.** The look described here was replaced by 63; the choices remain. At the user's request every notification uses Android's own templates and text sizes instead of custom layouts. The countdown is the system's, in the header; expanded, the day is a plain list with the next prayer in bold. The user chooses the details, the icon colour, whether reminders pop up, show on the lock screen and remove themselves, and can try one at once. The sample is for the real next prayer, so it says nothing false. Whether a channel pops up is fixed when Android creates it, so reminders that do not have channels of their own. The old text sizes are dropped from saved settings.
63. **Notification card.** Replaces the look of 62, which the user found plain. One card in the system's frame serves every notification: a headline, the time left in the accent colour, and one full-width line with the date and the city. During a fast the countdown also runs to iftar: on the second line when closed, in a row of its own when open. When Maghrib is next, both are one. Open, the day is a strip of icons, or a list with large text or long names. Sizes are the system's 16, 14 and 12 sp and follow the phone's font size. Colours adapt when the phone's theme changes.
64. **Notification icon.** Tonight's moon, the next prayer, or the arch. The moon is drawn from the phase that Dart computes for every prayer time, so it stays right without the app. Its dark side is faint and not empty, so a new moon still shows.
65. **Review of the whole app.** Pages of several hundred lines were split by what they show: settings, tasbeeh, and the day on the home screen. Unused texts, a package and generated leftovers were removed. Where Flutter has a widget for something that was built by hand, Flutter's is used: `RadioGroup` in a bottom sheet for choices, `ExpansionTile` for athkar topics, `PopupMenuButton` for the rest of a toolbar, `NavigationRail` on wide windows. What stays custom has no counterpart: the sky, the moon, the compass, and the native scheduling.
66. **Wide windows.** From 600 dp the navigation moves to a rail at the side, and pages keep to a readable width of 720 dp. Before, a phone on its side had little room between two bars, and rows on a tablet stretched across the screen.
67. **Athkar by topic.** The 133 chapters are sorted into eleven topics, each chapter in one, which a test checks. A chapter can be saved to the top of the page. The topics are ours; the chapters, texts and sources are unchanged.
68. **Sharing.** A dhikr with its source, a verse with its surah and number, and the times of a day go to the system's share sheet through Flutter's own channel. No package and no permission is needed.
69. **Backup.** One file holds the settings, alarms, bookmarks, reading progress, saved athkar and counters. Restoring replaces everything in one step or changes nothing, and files from before, which had only settings, still work. The user keeps the file; nothing is uploaded.
70. **Shortcuts.** Holding the app icon on Android offers the Quran, tasbeeh, Qibla and alarms. They open as links inside the app, and Back leads to the prayer times. A link to nowhere opens the prayer times. The four links are declared in the manifest, because a release build of Flutter ignores any other. Web pages cannot open them.
71. **Languages.** Thirteen: Arabic, English, French, Spanish, Portuguese, German, Turkish, Indonesian, Russian, Urdu, Bengali, Hindi and Simplified Chinese, chosen for the number of Muslims or speakers they reach. The ten new ones were written for the app and no native speaker has reviewed them. Religious texts were not translated: athkar and the meanings of surah names stay in Arabic and English, because no licensed translation was found. Tests check that every text and value is there, that a count is never shown as another one, and that every page fits a small phone with larger text.
72. **Fonts and languages.** Titles use Amiri where it has the letters. In Russian, Bengali, Hindi and Chinese they use the font of the app, so that one line never mixes two fonts. For the same reason, two app fonts without ğ, ş or İ are not offered in Turkish.


## Milestones

1. Foundation
2. Location and prayer engine
3. Home
4. Hijri
5. Settings
6. Notifications
7. Alarms
8. Athkar
9. Quran
10. Widgets, Live Activity, Qibla, iqama
11. Hardening, tests, README

The code for these was written while the toolchain downloaded, then compiled, analysed and tested together. Checks were therefore run on the whole app, not after each milestone as the brief asked.
