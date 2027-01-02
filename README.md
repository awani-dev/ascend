# Ascend: Prayer Times

Prayer times, Qibla, Hijri calendar and prayer-relative alarms for Android and iOS. Everything is calculated and stored on the device. The app makes no network calls, and the Android release cannot: it does not hold the `INTERNET` permission.

The Android app is under [Releases](https://github.com/awani-dev/ascend/releases).

| Document | Holds |
|---|---|
| [CLAUDE.md](CLAUDE.md) | The structure of the code, and the conventions that keep it tidy |
| [PLAN.md](PLAN.md) | Every decision with its reason |
| [PRODUCT.md](PRODUCT.md), [DESIGN.md](DESIGN.md) | What the app is for, and how it looks |
| [TRANSLATIONS.md](TRANSLATIONS.md) | The texts that wait for a review in each language |
| `docs/` | Older plans and reviews, kept as history |

## Setup

Needs Flutter 3.50 or later, JDK 17 and the Android SDK (platform 36). iOS needs a Mac with Xcode 26.

```sh
flutter pub get
flutter run
```

Checks:

```sh
dart format lib test tool
flutter analyze
flutter test
bash tool/check_offline.sh
flutter build apk --debug
```

To check what a release really contains, including permissions added by dependencies:

```sh
flutter build apk --release --split-per-abi
bash tool/check_offline.sh build/app/intermediates/merged_manifests/release/processReleaseManifest/arm64-v8a/AndroidManifest.xml
```

Golden images are in `test/widget/goldens` and were made on Windows. Text can render slightly differently on another system. If only those tests fail there, look at the images and run `flutter test --update-goldens test/widget`.

Files that are made, and tools:

| Command | Makes |
|---|---|
| `dart run tool/build_assets.dart` | The database of cities. See [tool/sources/README.md](tool/sources/README.md) |
| `dart run tool/build_tones.dart` | Notification tones |
| `flutter gen-l10n` | The texts in `lib/l10n/gen`, after changing an `.arb` file |
| `dart run tool/build_widget_texts.dart` | The texts of the phone's widget pickers, after changing them in an `.arb` file |
| `powershell -File tool/build_icons.ps1` | App icons, on Windows |
| `bash tool/pictures.sh home alarms` | A picture of these pages, in `build/pictures.png` |
| `bash tool/ship.sh <message file>` | Checks a copy of what is staged, and commits it if all is clean |
| `bash tool/phone.sh` | Builds a release and installs it on the connected phone, on Windows |
| `bash tool/release.sh <notes file>` | Builds and checks the APKs of `main`, one for all phones and a smaller one for each type of processor, and makes a draft of a release on GitHub, on Windows. Say in the notes which file is for whom. Needs `gh`, signed in |
| `dart run pigeon --input pigeons/messages.dart` in `packages/ascend_native` | The Dart, Kotlin and Swift bridge |

Measuring speed, with a phone connected and left unlocked for about three minutes:

```powershell
tool\measure\measure.ps1
```

It builds a copy with its own app ID and data, starts it several times, opens and scrolls the main pages, prints the times and removes the copy. With `-Apk before.apk,after.apk` it compares two builds. Starts vary by 100 ms or more, so let the builds take turns: `-Apk a.apk,b.apk,a.apk,b.apk -Modes @()`.

## Architecture

```
 lib/features/<feature>
   presentation ──▶ domain ◀── data
   (Riverpod, UI)   (pure Dart)  (SQLite, adhan_dart, hijri_core)
                       ▲
                       │ implements PlanScheduler, DevicePlatform
                  lib/platform
                       │ Pigeon
            packages/ascend_native
              ├─ Kotlin: AlarmManager, foreground services, widgets, receivers
              └─ Swift:  UserNotifications, AlarmKit, ActivityKit, BGTaskScheduler

 app opened ─┐
 settings ───┤
 location ───┼─▶ Replanner ─▶ SchedulePlan ─▶ native side replaces
 boot, clock ┤                                everything it had
 background ─┘
```

`lib/core` holds what several features use, and `test/support` what several tests use.

`lib/core/services.dart` is the only place where implementations are chosen. The app and the background isolate both build it.

WorkManager and `BGAppRefreshTask` only refill the plan. They never show a notification or ring an alarm.

## Dependencies

| Package | Used for |
|---|---|
| `adhan_dart` | Prayer time calculation |
| `hijri_core` | Umm al-Qura calendar |
| `timezone`, `flutter_timezone` | Time zone data and the device's zone |
| `geolocator` | One-off foreground location |
| `flutter_riverpod`, `go_router` | State and navigation |
| `material_ui`, `cupertino_ui`, `dynamic_color` | Interface |
| `sqlite3`, `shared_preferences`, `path`, `path_provider` | Storage |
| `cupertino_icons` | Icons for iOS-style controls |
| `file_picker` | Settings export and import, sounds and fonts of the user |
| `intl`, `package_info_plus` | Formatting, version number |
| `ascend_native` (local) | Alarms, notifications, widgets, sensors |

Data licenses are shown in the app under Settings and stored in `assets/licenses`.

## Android permissions

| Permission | Why |
|---|---|
| `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION` | Prayer times, Qibla and its satellites. Only while the app is open. Optional: a city can be chosen instead |
| `POST_NOTIFICATIONS` | Reminders |
| `USE_EXACT_ALARM`; `SCHEDULE_EXACT_ALARM` up to Android 12L | Ringing at the exact prayer time |
| `USE_FULL_SCREEN_INTENT` | The alarm screen over the lock screen |
| `FOREGROUND_SERVICE` with `SPECIAL_USE` and `SYSTEM_EXEMPTED` | The ongoing countdown, and the ringing alarm |
| `RECEIVE_BOOT_COMPLETED` | Restoring alarms after a restart |
| `VIBRATE` | Alarms, reminders, and one pulse when facing the Qibla |
| `ACCESS_NOTIFICATION_POLICY` | Do Not Disturb during prayer. Off until the user turns it on and grants access |
| `WAKE_LOCK` | Alarms |
| `ACCESS_NETWORK_STATE` | Added by Android's WorkManager library. It can only see whether a network exists, not use it, and Ascend does not read it |

### Google Play

Each of these needs a declaration in Play Console, and Google decides on it:

- **Exact alarms.** `USE_EXACT_ALARM` is limited to apps whose core purpose is an alarm clock, timer or calendar. Alarms at prayer times are a core feature here. If Google refuses, remove it and drop the `maxSdkVersion` from `SCHEDULE_EXACT_ALARM`. The app already asks for that permission when it is missing.
- **Full-screen intent.** Granted automatically only to alarm and calling apps. Otherwise users allow it in system settings, and the Reliability screen links there. Without it, an alarm still rings, with a normal notification.
- **`specialUse` foreground service.** The reason is written in the plugin manifest. Play asks for the same explanation and a short video.
- **Location.** Describe it as foreground use, processed on the device.
- **Privacy policy.** It is at https://awani-dev.github.io/ascend/privacy/, published from the branch `gh-pages`, and About links to it. Change it, and the Data safety form, whenever the app handles data differently.
- **The link to Patreon.** Google's [payments policy](https://support.google.com/googleplay/android-developer/answer/10281818) allows tips outside its own billing only if all of the money goes to the creator and gives no digital content or services. So the tiers on Patreon must offer no perks. If Google refuses the link all the same, remove `SupportCard` and the entry in the settings.

### Release signing

`flutter build appbundle` makes the bundle for Play, in `build/app/outputs/bundle/release/`. It is signed with the upload key, whose file and passwords are named in `android/key.properties`, as in [Flutter's signing guide](https://docs.flutter.dev/deployment/android#sign-the-app). Without that file it does not build. Keep the key and the file out of the repository, and a copy of both somewhere safe.

`flutter build apk --release -P publish=true` makes the APK for a release on GitHub, for all phones, with the same key. Add `--split-per-abi -P force-version-code-ignoring-abi=true` for a smaller one for each type of processor. `--target-platform` alone is not enough: such an APK installs on other processors too, and does not start there. Any other APK is signed with the debug key and is for testing only. Google Play signs the app again with a key of its own. So these three cannot replace each other on a phone: export a backup, uninstall, and install the other.

The path of the project folder ends up in the app. If it holds a name, build from a drive letter of its own: `subst R: <the folder above ascend>`, then build in `R:\ascend`, for an APK also with `-P kotlin.incremental=false`.

Raise the number after `+` in `version` in `pubspec.yaml` for every upload.

## iOS setup in Xcode

The app project, `Info.plist` and app entitlements are configured. The widget extension's files exist, but its target must be added in Xcode:

1. Open `ios/Runner.xcworkspace`. Select the Runner target, then **Signing & Capabilities**, and choose your team. If `app.ascend` is taken, change the bundle ID.
2. Check that these capabilities are present, and add any that are missing: **App Groups** with `group.app.ascend.shared`, **Time Sensitive Notifications**, and **Background Modes** with *Background fetch*.
3. **File > New > Target > Widget Extension.** Name it `AscendWidget`, tick *Include Live Activity*, and do not embed a configuration intent. Set its minimum deployment to iOS 16.2.
4. Delete the Swift files Xcode generated for the target. Add `ios/AscendWidget/AscendWidget.swift` and `ios/AscendWidget/Localizable.xcstrings` to the target instead. The second has the widgets' names in 13 languages.
5. In the target's build settings, set *Code Signing Entitlements* to `AscendWidget/AscendWidget.entitlements` and *Info.plist File* to `AscendWidget/Info.plist`.
6. Add the **App Groups** capability to `AscendWidget` with the same group.
7. In the Runner target's **Build Phases**, move *Embed Foundation Extensions* above *Thin Binary*. This avoids a build cycle error.
8. If you change the App Group name, change it in both entitlements files, `SharedPlan.swift` and `AscendWidget.swift`.

`Info.plist` already has the background task ID `app.ascend.replan`, `NSSupportsLiveActivities`, and the location and AlarmKit explanations.

## Adhan recordings

No recording of the adhan is included, because none was found with a license that clearly allows it. The "Adhan" sound is a generated placeholder tone.

To add one you have the rights to, replace both files and keep the name:

- `packages/ascend_native/android/src/main/res/raw/ascend_adhan_placeholder.wav`
- `packages/ascend_native/ios/ascend_native/Sources/ascend_native/Resources/ascend_adhan_placeholder.wav`

iOS plays at most 30 seconds of a notification sound. Users can also pick their own audio file in the app.

## What differs between platforms

- **iOS has no permanent notification.** The closest things are the Live Activity and the widgets. iOS ends a Live Activity after about 8 hours, and it can only be started while the app is open.
- **iOS allows 64 pending notifications.** Ascend uses up to 60 and refills them when the app opens or iOS grants background time. If the app stays closed for a long time, reminders run out.
- **iOS alarms** use AlarmKit on iOS 26 and later. Earlier versions get a series of notifications, which silent mode can mute.
- **Dismiss challenges are Android only.** iOS always shows its own stop button.
- **On Android 14 and later**, users can swipe the countdown away. Ascend puts it back while the setting is on.
- **Some Android makers stop background apps.** The Reliability screen links to the settings that matter.

## Needs verification on a real device

Automated tests cover the calculations, planning, storage and screens. They use fakes for the phone itself. The Android release has been installed and opened on one phone, an Honor with Android 16. The checklist below has not been completed. **No iOS code has been compiled**, because that needs a Mac.

Always open a release build on a phone before publishing. Release builds remove unused code, which can cause crashes that debug builds and tests do not show.

iOS, all of it: the build, notifications, AlarmKit, the Live Activity, widgets, background refresh, compass and sounds.

On both platforms:

- [ ] Turn on airplane mode before the first launch. Everything works, using a city from the list.
- [ ] In the setup, switch on the alarm for Fajr. It is on the alarms page afterwards, once, also after going back a step.
- [ ] Android: take a permission for alarms away from Ascend. The alarms page names the problem, and a tap leads to the page that solves it.
- [ ] Set an alarm for a few minutes ahead and lock the phone. It rings and shows its screen.
- [ ] Close the app from recents and restart the phone. Without opening the app, reminders and alarms still arrive on time.
- [ ] Android: set an alarm for a few minutes ahead, restart the phone and do not unlock it. The alarm rings and can be stopped.
- [ ] Android: set one alarm, switch the phone off before it and on again more than ten minutes after it. A notification names the missed alarm. Within ten minutes it rings instead.
- [ ] Refuse the location permission and open the app a few times. It does not ask again.
- [ ] Change the time zone, then the time. Prayer times and alarms follow.
- [ ] Watch the Hijri date at Maghrib. It changes at that minute.
- [ ] On home, "Day ends in" counts down with seconds and its ring fills. At Maghrib it becomes "Night ends in", until Fajr.
- [ ] Turn on the system's reduced motion setting. Screens change without animation.
- [ ] Android: compare the countdown notification with a clock after an hour with the screen off.
- [ ] Android: read the countdown, a reminder and an alarm notification, closed and expanded, in light and dark. The date and city are on one line.
- [ ] Android: try each **Notification icon**. The moon matches the one on the home screen.
- [ ] Android: turn off **Pop up on screen** and tap **Test notification**. It arrives in the panel without appearing over the app.
- [ ] Android: add both widgets from settings and from the launcher's own list, where each shows a picture of itself. Change the style, background, opacity, text size and contents. They match the preview.
- [ ] Android: make each widget as small and as large as it goes. Nothing is cut off. A tap opens the prayer times.
- [ ] Android, with a 12-hour clock: "Today's prayers" over the whole width and one row high shows all five prayers with their times.
- [ ] Settings, Alarms, Test alarm: start one, lock the phone, and check the sound, vibration and lock screen. Snooze it, then cancel it.
- [ ] iOS: the same, with and without permission for system alarms.
- [ ] Android: turn the alarm volume all the way down, or Do Not Disturb on without alarms. The Alarms settings name it, and the button opens the right page.
- [ ] Android: hold a widget and choose its settings. The widget page of the app opens on that widget, and a change shows on the home screen.
- [ ] Android: with the background "System", switch the phone between light and dark. The widgets follow.
- [ ] Open home before a prayer, after Asr and at night. The next prayer, the time left and the marked row agree, and the five prayers are in view without scrolling on a usual phone.
- [ ] Set an alarm at a clock time and one with a different time for each day. Each rings at its own time.
- [ ] Look at the sky on home in the morning, at noon, near Maghrib and at night. The sun moves across it, and every word is easy to read.
- [ ] Scroll home, alarms and settings to the end. Nothing stays hidden below the floating bar, with gestures and with buttons at the bottom of the phone.
- [ ] Tap a bell on home. It changes, says so, and does not open the page of the prayer. A tap beside it does.
- [ ] Scroll down on home, alarms and settings. The status bar leaves, and returns on scrolling up, without a jump.
- [ ] Pick the black and white accent. The sky, alarms and notifications keep their colours.
- [ ] Pick a colour of your own in Appearance. The app, the widgets and the countdown notification take it, in light and in dark mode.
- [ ] Scroll home on a small phone or with large text. The clock and battery stay readable, in light and dark.
- [ ] Try each reminder vibration, and `Vibrate only` at a prayer time with the adhan chosen.
- [ ] Turn on Do Not Disturb during prayer. It goes on and off on time, stays on if you had turned it on yourself, and stays off if you end it early.
- [ ] Android: set the alarm volume to 40% and let an alarm ring, with and without the volume rise. It is quieter than at 100%, and still audible.
- [ ] Compare the moon page with the real moon.
- [ ] Turn slowly on the Qibla page. The ground, the path and the Kaaba follow without trailing or stuttering, and the phone buzzes once when the Kaaba is under the mark. The view is there as the page opens, and the direction and accuracy fade in together.
- [ ] On the Qibla page, away from metal, turn once around with the phone. The direction agrees with a map or a landmark, and the degrees of accuracy get smaller. Hold a magnet or a speaker close: the direction stays for a while, then the page warns instead of pointing wrong. It recovers soon after the magnet is gone.
- [ ] On the Qibla page, turn away from the Kaaba. Its icon waits at the side to turn to.
- [ ] Choose the place by GPS, outdoors and then indoors. The Qibla page shows a small and then a larger distance.
- [ ] On home, the arrows and a swipe show other days, and after Isha it shows tomorrow. Leave the app on another day and come back: it shows today again.
- [ ] Set an iqama a few minutes after the next prayer, with a reminder 5 minutes before it. Home counts to the prayer, then to the iqama, then to the next prayer, and the reminder arrives.
- [ ] Android: turn on the silence for one prayer on its page, with an iqama. The phone is silent from the iqama on, for as long as chosen, and only during that prayer.
- [ ] On home, tap the city to choose another one, and **Qibla** for the compass. Tap the Hijri date. The calendar opens, and its first card leads to the moon.
- [ ] With **Time format** on "System", change the 24-hour clock in the settings of the phone. Home, the countdown notification and the widgets change with it.
- [ ] Under **Font** in Appearance, add a font file of your own. Every page and title changes, also after a restart. Delete it: Inter or Cairo is back. A file that is no font is refused.
- [ ] Switch to Arabic and to Urdu. Every page is in Cairo, and nothing is cut off above or below the letters.
- [ ] Android: update a phone that used the Quran, athkar or Memorize. The app opens, and the alarms, settings, sounds and city are as before.
- [ ] After Fajr, shortly before Dhuhr, and from Asr to Maghrib, the last line of the first card says that there are no voluntary prayers and until when. At other times it says until when they are allowed. A tap explains it.
- [ ] Update a phone on which the cards of home were arranged, or Dhuhr had a fixed time. The app opens as before, and Dhuhr still has that iqama.
- [ ] Pick a few shapes and colours of the app icon in Appearance. The launcher shows it, its shortcuts still open, and a tap on the countdown notification and on a widget still opens the app.
- [ ] Turn on the sunrise and Duha bells. Their reminders arrive.
- [ ] Tap the bell of the next prayer once: the phone vibrates, and that reminder only vibrates. Tap again: the notification comes without sound or vibration. The day after, it sounds again.
- [ ] Make a yearly alarm for a Hijri date. It says when it rings next, and the date matches the calendar page.
- [ ] Make an alarm for the last 10 days of Ramadan. The list names it so, and the date of its next ring matches the calendar page.
- [ ] Open the calendar in Ramadan and in Shawwal. The days of fasts are filled, the legend names them, and Eid is never filled. A tap on such a day names its hadith.
- [ ] Update a phone that had a fasting plan. The app opens as before, no suhoor or iftar reminder arrives any more, and all alarms are still there.
- [ ] Let an alarm before Fajr ring and snooze it. When it rings again, the time until Fajr is shorter by as much, and it runs down each second.
- [ ] Android: let two alarms ring one minute apart without touching the first. The page changes to the second.
- [ ] Back up with a sound of your own and another app icon, install Ascend on a second phone and restore. The sound plays, the icon changes once the app is out of sight, and the alarms are registered.
- [ ] Android: a reminder in advance counts down, and disappears at the prayer time.
- [ ] Android: check the icon in the launcher, also with themed icons on, and in the status bar.
- [ ] iOS: check the default, dark and tinted icons.
- [ ] Android: swipe the countdown away. It returns.
- [ ] Android: try each dismiss challenge, and snooze.
- [ ] Android: with the largest text of the phone, let an alarm with each challenge ring. Every button can be reached. In place of shaking, a sum can be solved. A wrong sum says so.
- [ ] Android: change the vibration of reminders a few times. The phone's notification settings for Ascend show one "Prayer reminders" for each kind in use, not one for each kind ever tried.
- [ ] Reset the settings, then take it back under **Your data**. Everything is as before, and the alarms are registered again.
- [ ] iOS: the Live Activity and each widget count down correctly: small, medium, large, and the three on the Lock Screen. Also try the tinted and clear styles. A tap opens the prayer times.
- [ ] iOS: leave the app closed for two days. Reminders continue.
- [ ] Choose pure black on an OLED screen. The background pixels are off.
- [ ] Android 12 and later: dynamic colour follows the wallpaper.
- [ ] Compare the Qibla with a known direction, away from metal.
- [ ] Outside, open the Qibla page. Within a minute or so the satellites are found, and the accuracy and their number change now and then. Indoors it says that it is searching.
- [ ] Leave the Qibla page or the app. The phone's location sign disappears.
- [ ] Turn the phone's location off, and take the exact location away from Ascend. The row says what is missing, and a tap leads there.
- [ ] Hold a magnet or speaker near the phone on the Qibla page. The accuracy falls and a warning appears. A figure of eight brings it back.
- [ ] Move the magnet away slowly. While the accuracy is low but not hopeless, the direction is faint, has a "~" and says by how much it can be off. It never says that you face the Qibla.
- [ ] Android: hold the app icon and open each shortcut. Back leads to the prayer times.
- [ ] Share the times of the day. The text arrives complete in another app.
- [ ] On the page of the month, download Ramadan as a PDF and as a calendar file. The PDF opens with one page, and the calendar app shows the prayers at the right times.
- [ ] Back up, change something, and restore the file. Settings, alarms, sounds and fonts return, and the alarms ring.
- [ ] Turn the phone on its side, and try a tablet. The navigation moves to the side and nothing is cut off.
- [ ] Switch to each language you know. Reminders, the countdown and the widget follow.
- [ ] Read the texts under the settings in your language. None is cut off, and each says what really happens. The list is in [TRANSLATIONS.md](TRANSLATIONS.md).
- [ ] Add a recording of the adhan and choose Full adhan. It plays at prayer time, and the reminder before it has the chime.
- [ ] iPhone: the alarm editor has a Snooze switch, and there is no quiet start.
- [ ] Use TalkBack and VoiceOver on home, alarms and settings.
- [ ] Compare a week of prayer times with your local mosque, and adjust by minutes if needed.

## Known limitations

- If Ascend is force-stopped while its Do Not Disturb is on, it stays on until Ascend is opened or the user turns it off.
- Prayer times are calculations. Tests compare them with published tables for eight cities, but a mosque may use its own table.
- Hijri dates follow the Umm al-Qura calendar. Local moon sighting can differ by a day or two, so there is a manual offset. Dates outside 1318–1500 AH are not shown.
- The ten languages added last were not reviewed by native speakers. See item 71 in [PLAN.md](PLAN.md). Texts that are new since then need a review in all twelve translations. See [TRANSLATIONS.md](TRANSLATIONS.md).

## Size and speed

The release APK for current phones (arm64) is about 30 MB, and 28 to 31 MB for the other processor types. The list of cities is about 3 MB of that before compression. A debug APK is much larger.

The countdown on Android is drawn by the system, so the app does not wake each second. On-screen timers stop when the app is hidden. The cities are read from SQLite as needed, not loaded at startup. What was measured on a phone is in item 115 in [PLAN.md](PLAN.md).
