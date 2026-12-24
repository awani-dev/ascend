# Ascend: production audit

Phase 0 of the production-quality work. **No app code was changed.** Audited at
commit `4caff13` on branch `production-quality`, 24 December 2026.

How each finding was checked:

- **[tested]** reproduced with a throwaway test that was removed again
- **[phone]** checked on the connected Honor phone, read-only
- **[code]** found by reading the code; not reproduced on a device

Severity:

| Level | Meaning |
|---|---|
| Critical | An alarm is missed or data is lost, and the user is not told |
| High | The app says something untrue, loses work, or cannot be published |
| Medium | Confusing, fragile or wasteful, with a way around it |
| Low | Polish and housekeeping |

Paths are shortened: `native/` is
`packages/ascend_native/android/src/main/kotlin/app/ascend/bridge/`, and
`features/`, `core/` and `platform/` are inside `lib/`. Once a file has been named, only its name is repeated.

---

## 1. Assumptions about the app

The APP CONTEXT part of the brief was empty, so this is inferred. Please correct
anything that is wrong.

- **What it is:** an offline prayer companion with prayer times, adhan
  reminders, alarms, Qibla, Quran, athkar, dhikr counter, fasting plan and Hijri
  calendar.
- **Who it is for:** Muslims of any age and technical skill, in 13 languages,
  including Arabic and Urdu from right to left.
- **Platforms:** Android first, and it runs on a real phone. iOS code exists but
  **has never been compiled**, because there is no Mac.
- **Promises to keep:** no internet permission, no accounts, no ads, authentic
  sources, alarms that ring.
- **Most important flows:** see the next prayer; get woken for Fajr; continue
  reading the Quran; read the athkar that are due.

## 2. Structure

- `lib/features/<feature>/{domain,data,presentation}` with 11 features. Domain
  code is pure Dart.
- `lib/core` holds shared parts. `core/services.dart` builds everything once.
- State: Riverpod 3. Navigation: go_router. Storage: SQLite for user data,
  shared preferences for settings, three read-only databases for content.
- `packages/ascend_native` holds alarms, notifications, widgets, compass and
  vibration in Kotlin and Swift, reached through generated Pigeon code.
- Every change goes through one path, `RescheduleEverything`
  (`features/notifications/domain/schedule_plan.dart:461`): it builds a plan,
  and native code stores and registers it.

The architecture is sound and consistent. **I do not propose changing the
architecture or the state management.**

## 3. Baseline

| Measure | Result |
|---|---|
| Flutter / Dart | 3.50.4 / 3.14.4, the latest stable |
| `flutter analyze` | 0 issues |
| `dart format` | 192 files, 0 to change |
| `dart fix --dry-run` | nothing to fix |
| Tests | 349 pass, 0 fail (58 s) |
| Line coverage | 78.3 %, generated text code included |
| Kotlin and Swift tests | none |
| Outdated packages | `sqlite3` 3.9.3 → 3.9.4; a few indirect ones |
| Android build tools | AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20 (above the minimums) |
| Release APK | arm64 31.3 MB, armv7 29.5 MB, x86_64 32.5 MB |
| Largest assets | 18 font families 5.5 MB, cities 3.1 MB, Quran 2.5 MB |
| Code | about 29,300 Dart lines and 9,400 native lines, generated code included |
| Secrets, keys, web addresses, INTERNET permission | none found |
| Unused texts, stray prints, TODOs | none found |

Least tested: `platform/device_platform.dart` (0 %), the do-not-disturb page
(21 %), the location page (39 %), `core/services.dart` (40 %),
`location_data.dart` (41 %), `platform/user_files.dart` (50 %) and the
reliability page (54 %). These are also where several findings below are.

**Speed was not measured.** Start-up time, dropped frames and memory need a
profile run on the phone, which belongs to Phase 4. Performance entries below
are suspicions from reading, not results.

---

## 4. Findings

### Critical

**C1. Alarms do not ring after a restart until the phone is unlocked.** [code]
`packages/ascend_native/android/src/main/AndroidManifest.xml:29-39`,
`native/PlanStore.kt:18-19`
Android clears all alarms when the phone turns off. Ascend only sets them again
after `BOOT_COMPLETED`, which arrives after the first unlock, and its plan is
stored where it cannot be read before that. On a phone with a screen lock that
restarts at 3 am, the Fajr alarm is lost without a word. Android has a documented way to
handle this for alarm apps, Direct Boot.
*Fix:* keep a copy of the plan in device-protected storage and listen for
`LOCKED_BOOT_COMPLETED`. That copy holds times, prayer names, alarm labels and
possibly the city, and is readable before the unlock. Decision D2.

**C2. Settings that cannot be read are treated as no settings, and every alarm
is cancelled.** [tested]
`core/data/user_repositories.dart:102-107`,
`features/settings/domain/app_settings.dart:305-315`,
`features/notifications/domain/schedule_plan.dart:484-489`
One unknown value is enough. The app silently starts from defaults, has no city,
applies an empty plan, and the next change overwrites the old settings. Broken
JSON is worse: the error is not caught (`lib/main.dart:14`), so the app never
gets past its launch screen. Unlikely in daily use, but total when it happens,
and nothing is logged.
*Fix:* keep the unreadable text under a second key, read each section on its
own so that one bad value costs one section, leave the current alarms alone, and
tell the user.

**C3. One damaged alarm hides and stops all of them.** [tested]
`core/data/user_repositories.dart:16-21`,
`features/alarms/presentation/alarms_screen.dart:73`
Loading throws, so the page shows the friendly "no alarms yet" state as if they
had been deleted, and no new plan is made. Ringing stops once the last stored
plan runs out.
*Fix:* skip and keep the bad row, load the others, show an error state.

### High

**H1. Home shows ringing bells while all reminders are off.** [tested]
`features/notifications/domain/reminders.dart:469-475`,
`features/prayer_times/presentation/day_times.dart:452-454`
With "Prayer reminders" off, the bell of Fajr still reads "Sound". The user
believes they will be called and will not be. The warning on home only appears
when the *phone* blocks notifications.
*Fix:* show the bells as off, and let a tap offer to turn reminders on.

**H2. Restoring a backup replaces everything at once, with no way back.** [code]
`features/settings/presentation/data_view.dart:68-97`
The small print says that it replaces everything, but picking a file starts it
immediately. Picking an old file by mistake loses months of progress.
*Fix:* confirm first, showing the date and contents of the backup. Keep the
previous state so that it can be undone.

**H3. Android may copy private data to the user's Google account.** [phone]
`android/app/src/main/AndroidManifest.xml:7`
`allowBackup` is on with no rules, so Android's Auto Backup may include the
location, alarms and reading progress. The app says "It stays on this phone"
(`lib/l10n/app_en.arb:372`). Decision D1.

**H4. The release is signed with the debug key.** [code]
`android/app/build.gradle.kts:35`
It cannot be published like this. A new key also means that the app has to be
uninstalled once on your phone, so a backup must be made and checked first.
Decision D3.

**H5. "Full adhan" plays a placeholder tone.** [code]
`features/notifications/presentation/alert_tiles.dart:62-70`
The option promises something the app does not have, and says so only after it
has been chosen. Decision D4.

**H6. A reminder disappears if its sound cannot be played.** [code]
`native/RingService.kt:97-112`, `native/RingService.kt:227-232`
When playing fails, `finish()` also removes the notification, so nothing is
left of the prayer reminder.
*Fix:* keep the notification.

**H7. Failures are invisible.** [code]
`core/providers.dart:68-78`, `lib/main.dart:9-27`
If planning the alarms fails, nobody is told and nothing is written down. There
is no global error handler and no log, so a user cannot report what happened.
*Fix:* an error state on home, one retry, and a small log that stays on the
phone and that the user can share.

**H8. "Prayer reminders" also silences athkar, fasting, sunrise and Duha.** [code]
`features/notifications/domain/schedule_plan.dart:163`,
`features/settings/presentation/athkar_settings_view.dart:75-85`
Only the fasting page mentions it. On the athkar page the reminders look active
and never arrive.
*Fix:* name it for what it does and show the notice on both pages.

**H9. "Reset settings" removes more than it says.** [code]
`features/settings/presentation/data_view.dart:99-135`
The text lists what is kept. It does not say that the fasting plan, time
corrections, iqama times, reminders and the look are deleted.
*Fix:* say so, and offer undo.

**H10. Alarms missed while the phone was off are never mentioned.** [code]
`native/TriggerScheduler.kt:25-42`, `schedule_plan.dart:518-539`
A one-time alarm is switched off as if it had rung.
*Fix:* a quiet "Missed alarm, 05:34" notification.

**H11. The app can ask for the location every time it opens.** [code]
`lib/app.dart:50-64`, `features/location/data/location_data.dart:96-99`
For people who use GPS and allowed it "only this time", every return to the app
asks again. Closing the question also counts as a return, so it may repeat.
*Fix:* never ask from this check; only ask after a tap.

**H12. The alarm editor throws changes away without asking, and saving can
mislead.** [code]
`features/alarms/presentation/alarm_editor.dart:14-20`, `:44-55`
Swiping the sheet down discards everything. Saving an alarm that was off turns
it on silently. If notifications are refused at that moment, the sheet closes as
if all were well, and the alarms page has no warning of its own.
*Fix:* ask before discarding, confirm with "Rings in 7 h 12 min", warn on the
alarms page when alarms cannot ring.

### Medium

**Reliability**

- **M1. The background settings shortcut opens Huawei's app on Honor phones.**
  [phone] `native/AscendNativePlugin.kt:224-227`. This phone has
  `com.hihonor.systemmanager` instead. It falls back to the general app page,
  not to the one setting that matters most for alarms.
- **M2. A place chosen by hand can be overwritten.** [code] `lib/app.dart:57-67`.
  The GPS check can take up to 25 seconds and then replaces a city chosen
  meanwhile.
- **M3. Moving to a new country does not suggest checking the method.** [code]
  `lib/app.dart:66-69`. The location page does
  (`features/location/presentation/location_screen.dart:55-68`), but its message
  has no button.
- **M4. Two background jobs can block each other.** [code]
  `native/ReplanWorker.kt:76-82`. They share one slot, so one waits for a
  minute and retries.
- **M5. Early database upgrades can stop halfway.** [code]
  `core/data/databases.dart:54-81`. They run without a transaction. Only very
  old installs are affected.
- **M6. Failed exports and added sounds give no message.** [code]
  `platform/user_files.dart:22-34`, `:75-82`.
- **M7. Playing a sample can crash on a bad sound file.** [code]
  `native/AscendNativePlugin.kt:247-261`. Only one kind of error is caught.
- **M8. Added sounds can never be removed.** [code] `platform/user_files.dart`.
  There is no button, and the files stay.
- **M9. iOS has never been compiled.** [code] It also has no `PrivacyInfo.xcprivacy`,
  and shows two options that iOS ignores: the volume ramp
  (`features/settings/presentation/alarm_defaults_view.dart:61-71`) and an
  alarm's own vibration (`features/alarms/presentation/alarm_editor.dart:151-156`).

**Confusing for a first-time user**

- **M10. The same bell means two different things.**
  `day_times.dart:435-487`. For a prayer it changes the next one only. For
  sunrise, Duha, midnight and the last third it changes every day. Only a
  two-second message says which.
- **M11. A stray tap on a bell can silence Fajr.** `day_times.dart:535-556`.
  There is no undo, and the third state is silence.
- **M12. "Remember where I stopped" does something else.**
  `features/settings/presentation/quran_settings_view.dart:30-35`,
  `features/quran/presentation/quran_screen.dart:32,71`. The place is always
  remembered. The switch hides a card on the Quran page.
- **M13. Loading and errors look like "nothing here".**
  `features/onboarding_permissions/presentation/reliability_screen.dart:28-29`
  can say "Nothing is scheduled" while loading. The pattern
  `.value ?? const []` occurs 23 times in `lib`.
- **M14. A typed time zone is ignored.** `location_screen.dart:300-314`. Unless
  it is picked from the list, the old one is saved without a message, and all
  times are wrong.
- **M15. Clearing counts has no undo.**
  `features/athkar/presentation/tasbeeh_counter_screen.dart:315-319` sits right
  beside the large count button.
  `features/athkar/presentation/athkar_reader_screen.dart:259-263` clears a
  whole session.
- **M16. The notification page has about 30 controls in one list.**
  `features/notifications/presentation/notification_settings_view.dart`. A
  prayer's rule is summed up as "−10 · At prayer time · +5" (`:343-352`).
- **M17. Technical words:** "High latitudes", "One seventh of the night",
  "Umm al-Qura", "Reschedule everything now", "Pure black (OLED)", and time zone
  names in the city results (`location_screen.dart:179`).
- **M18. About 20 settings have no explanation,** among them the Asr method, the
  high-latitude rule, time corrections, snooze limit and dismiss challenge.
- **M19. The Qibla page is a dead end without a city.**
  `features/prayer_times/presentation/qibla_screen.dart:117-121`. It has a text
  but no button. *You asked me not to touch this page, so I will only do this if
  you say so.*

**Accessibility**

- **M20. The alarm screen may not fit.** `native/AlarmActivity.kt:92`, `:228`.
  It has a fixed 72 sp clock, fixed button heights and no scrolling.
- **M21. The shake challenge has no alternative** for people who cannot shake
  the phone, and a wrong sum clears the field without a word.
  `native/AlarmActivity.kt:116-149`.
- **M22. Accent colours are read out as "Accent color 3".**
  `features/settings/presentation/appearance_view.dart:68-70`.

**Performance, measured in Phase 4** (results in PLAN.md, decision 115: only M26
is changed, the others showed nothing to gain)

- **M23. The app waits for services, settings and dates before its first
  frame.** `lib/main.dart:13-14`, `core/services.dart:70`.
- **M24. Searches run on the thread that draws the screen.**
  `features/quran/data/sqlite_quran_repository.dart:74-78`,
  `location_data.dart:22-26`. Both scan the whole table.
- **M25. The Hijri date is worked out again after any change of settings.**
  `core/providers.dart:135`. It needs two of them.
- **M26. GPS may run for up to 25 seconds at every opening.** `lib/app.dart:62`.
  Costs battery.

### Low

- **L1.** Quran search stops at 100 results without saying so
  (`sqlite_quran_repository.dart:70`).
- **L2.** Old notification channels pile up in the phone's settings, all named
  "Prayer reminders" (`native/Notifications.kt:269-292`).
- **L3.** Old copies of the content databases are never deleted
  (`core/data/databases.dart:22-35`).
- **L4.** On home, a tap on the date returns to today, with nothing to show it
  (`day_times.dart:146-148`).
- **L5.** "Not fasting" on home can be tapped to change the answer, but looks
  like plain text (`features/fasting/presentation/fasting_line.dart:183-195`).
- **L6.** "Undo" of single fasting days clears all of them at once
  (`features/fasting/presentation/fasting_plan_screen.dart:240-253`).
- **L7.** The search fields for athkar have no clear button
  (`features/athkar/presentation/athkar_screen.dart:91-96`).
- **L8.** "Wallpaper colors" is offered where it does nothing
  (`appearance_view.dart:52-55`).
- **L9.** Tapping a reminder opens home, not what it was about
  (`native/Notifications.kt:119-234`).
- **L10.** The backup file is readable by anyone who has it and contains the
  location. The app should say so.
- **L11.** Bad values in an internal address throw (`lib/router.dart`). They
  cannot come from a web page.
- **L12.** The plugin asks for an older Dart and Flutter than the app
  (`packages/ascend_native/pubspec.yaml:7-8`).
- **L13.** Duplicates: the reminder helper in `athkar_settings_view.dart:20-42`
  and `fasting_settings_view.dart:24-47`, and two confirmation
  dialogs (`data_view.dart:107`, `readings_sheet.dart:169`).
- **L14.** Fourteen Dart files are longer than 500 lines. The longest are
  `quran_reader_screen.dart` (675), `quran_screen.dart` (650),
  `fine_controls.dart` (638) and `day_times.dart` (638), plus `WidgetViews.kt`
  (554).
- **L15.** Three `// ignore` comments in `lib` and one for line length in the
  list of dhikr. Each gives a reason or guards a deliberate choice, but the
  brief forbids them, so Phase 2 will try to remove them.

---

## 5. Walkthrough as a first-time user

| Screen | Where someone hesitates or goes wrong | Finding |
|---|---|---|
| Welcome and permissions | Blank while the state loads | M13 |
| Home | Bells lie when reminders are off; two meanings of one bell; stray taps | H1, M10, M11 |
| Home, without a city | Clear, with one button | – |
| Qibla | Dead end without a city | M19 |
| Alarms | Empty state after an error; no warning when alarms cannot ring | C3, H12 |
| Alarm editor | Lost changes; no confirmation of when it rings | H12 |
| Quran | A setting that hides the main card; search limit | M12, L1 |
| Athkar and counter | Clearing without undo | M15 |
| Fasting plan | Clear; "undo" clears everything | L6 |
| Calendar, month, moon | No serious problems found | – |
| Location | Time zone ignored; codes in the results | M14, M17 |
| Notification settings | Length, codes, scope of the main switch | H8, M16, H5 |
| Prayer time settings | Technical words without help | M17, M18 |
| Backup and reset | Mistakes that cannot be undone | H2, H9 |
| Reliability | "Nothing is scheduled" while loading; wrong Honor page | M13, M1 |
| Ringing alarm | Large text may not fit; shaking has no alternative | M20, M21 |

---

## 6. Plan

Each phase ends with format, analyze, all tests, a release build and the offline
check. Commits stay small and nothing is merged without your word.

1. **Safety net and upgrade.** First tests around storage, planning and backup,
   then C1–C3, H6, H7, H10, H11, M1–M8. Update `sqlite3` and the plugin's
   minimum versions. New code only adds storage keys; existing keys, tables and
   file formats stay as they are, and old backups must still load.
2. **Clean code.** Split the longest files, merge the duplicates, remove the
   `ignore` comments. No change in behaviour.
3. **Naming.** Dart names only. Stored names, routes and channel IDs stay.
4. **Performance.** Measure on the phone first, then M23–M26, then measure
   again. Anything without a measured gain is dropped.
5. **User experience.** H1, H2, H8, H9, H12, M10, M11, M13–M15, M20–M22 and the
   low ones. Your design stays; anything larger is shown to you first.
   *Done on 24 December 2026, see item 116 in `PLAN.md`. M19 is open, because the
   Qibla page stays as it is. The name of the main switch (H8) and the hint of
   the reset (H9) come with the texts of phase 6. On iOS a reminder still opens
   the app and not its athkar (L9).*
6. **Explanations and wording.** H5, M12, M16–M18. You get the table of current
   and proposed texts before anything is edited. New translations are marked for
   review by native speakers.
   *Done on 24 December 2026, see `WORDING.md`, item 117 in `PLAN.md` and
   `TRANSLATIONS.md`.*
7. **Suggestions.** `SUGGESTIONS.md` with ideas only.
   *Written on 24 December 2026. Nothing in it has been built.*

## 7. Decisions I need from you

| | Question | My recommendation |
|---|---|---|
| D1 | Should Android be allowed to back up Ascend to the user's Google account? | **No.** Turn it off, so "It stays on this phone" is true. Your own backup file remains. |
| D2 | May alarm times and labels be stored where they can be read before the first unlock? | **Yes.** Without it C1 cannot be fixed. Coordinates stay in the protected part. |
| D3 | Release key | Leave it until you want to publish. You create and keep the key; I prepare the build for it. |
| D4 | "Full adhan" without a recording | Hide it until the user has added a recording. People who already chose it keep it. |

## 8. What was not tested

- C1 and H10 on a device: that needs a restart of your phone, and I will ask
  first.
- H6 and H11 on a device: that needs a broken sound file and a changed
  permission.
- Speed, battery and memory.
- Anything on iOS, and tablets or other phones than this Honor.
- Large text, screen reader and right to left were judged from code and existing
  tests, not by using every screen that way.
- Whether Auto Backup is active in the Google account on this phone.

## 9. Sources

- [Direct Boot](https://developer.android.com/privacy-and-security/direct-boot)
- [Schedule alarms](https://developer.android.com/training/scheduling/alarms)
- [Auto Backup](https://developer.android.com/identity/data/autobackup)
- [`<application>` in the manifest](https://developer.android.com/guide/topics/manifest/application-element)
- [Flutter: minimum Android build tools](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions)
- [Flutter: `material_ui`](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [What's new in Flutter 3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50)
