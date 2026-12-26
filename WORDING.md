# Ascend: wording

Phase 6 of the production-quality work. **Approved and built on 24 December
2026,** with changes A to F of section 15. "Now" is the text from before. Every
control was checked against the code that it runs.

How to read the tables:

- **–** in "Now" means that there is no explanation today.
- **Name:** is the label of the control, **line:** the small text under it.
- Where the text depends on the state, both are given as *on* and *off*.
- Only what changes is listed. Section 14 names what stays, and why.

Rules used: one sentence where possible, everyday words, what happens and why it
matters, never the label again. Quran, athkar, sources and rulings about fasting
and prayer are not touched. Names under which data is stored stay as they are.

---

## 1. Notifications

| # | Control | Now | Proposed |
|---|---|---|---|
| 1 | Main switch | **Name:** Prayer reminders. No line | **Name:** Reminders. **Line,** *on:* "For prayers, athkar, fasting and other times." *off:* "No reminder arrives. Alarms still ring, and the countdown stays." |
| 2 | Notice on the athkar and fasting pages while the switch is off | Prayer reminders are off in the notification settings, so these reminders will not arrive. | Reminders are off in the notification settings, so these will not arrive. |
| 3 | Name of the category in the phone's own settings | Prayer reminders | Reminders |
| 4 | First row of the reminders | Default for all prayers | All prayers |
| 5 | A prayer that follows it | Same as default | Same as "All prayers" |
| 6 | Button that removes a prayer's own settings | Use the default | Use the settings of "All prayers" |
| 7 | Summary of a prayer | −15 · At prayer time · +5 | 15 min before · At prayer time · 5 min after |
| 8 | "At prayer time" for sunrise, Duha, midnight and the last third | At prayer time (these are not prayer times) | At sunrise, At Duha and so on |
| 9 | Alert type | **Name:** Alert type. No line | **Name:** How it alerts. **Line,** *Silent:* "Arrives without sound or vibration." *Sound:* "Stays quiet while your phone is on silent or Do Not Disturb." |
| 10 | Full adhan, with your own recording | Ascend has no adhan recording and plays a placeholder tone. Add your own recording under Sound. | Plays your whole recording at prayer time. You can stop it from the notification. |
| 11 | Full adhan, chosen earlier without a recording | The same text | Choose your recording under Sound. Until then a short tone plays. |
| 12 | Quiet hours | Reminders still arrive but make no sound. Alarms always ring. | Reminders in these hours arrive without sound or vibration, Fajr too if it falls in them. Alarms still ring. |
| 13 | Silence the adhan | Full adhan alerts arrive silently. | Your recording does not play. The reminder arrives without a sound. |
| 14 | Adhan volume | **Name:** Adhan volume. A share of your phone's own volume, which still applies. | **Name:** Volume of your own sounds. **Line:** "For the adhan and other sounds you added. 100% is as loud as your phone's ringtone." |
| 15 | Switch of the countdown | Show the countdown | Show the next prayer |
| 16 | "Countdown" as a detail (notification, reminders and widget) | Countdown | Time left |
| 17 | Its line in the countdown notification | – | When off, only the time of the prayer shows. |
| 18 | List all prayers when expanded | – | Swipe down on the notification to see them. |
| 19 | Remove after | – | Reminders in advance also disappear when their time comes. |
| 20 | Phone notification settings | Turn single types of notification on or off. | Your phone can also silence or hide each kind of notification. |

## 2. Prayer time method

| # | Control | Now | Proposed |
|---|---|---|---|
| 21 | Method | – | Mostly changes Fajr and Isha. Choose the one your mosque uses. |
| 22 | Asr time | – | The schools differ on when Asr begins. With Hanafi it is later. |
| 23 | High latitudes | **Name:** High latitudes. No line | **Name:** Fajr and Isha on short nights. **Line:** "Matters far from the equator, where it may not get fully dark in summer." |
| 24 | Its choices | Automatic · Middle of the night · One seventh of the night · Twilight angle | Automatic (recommended) · Up to the middle of the night · Within the first and last seventh of the night · By the angle of the method |
| 25 | Message when there are no times | Another setting for high latitudes may help. | Another choice for short nights may help. |
| 26 | Button | Reset to suggested for my region | Use the usual method for my country |
| 27 | Adjust times (minutes) | – | For a mosque that is always a few minutes earlier or later. Reminders and alarms move too. |
| 28 | Iqama | Shows the iqama time at your mosque, counted from the adhan. | Shows the iqama of your mosque below each prayer on home, counted from the adhan. It does not remind you. |

## 3. Location

| # | Control | Now | Proposed |
|---|---|---|---|
| 29 | Use my location | – (only the welcome page explains it) | Your position stays on this phone. |
| 30 | Update when I travel | When off, Ascend asks before changing your location. | *on:* "When you open Ascend in another place, the times follow by themselves." *off:* "When you open Ascend in another place, it asks first." *city chosen by hand:* "Works after you tap Use my location." |
| 31 | Cities in the results | DE · Europe/Berlin | DE · Berlin time |
| 32 | Enter coordinates | – | For places that are not in the list. South and west are negative. |
| 33 | Button after moving | Update | Use this place |

## 4. Alarms: settings

| # | Control | Now | Proposed |
|---|---|---|---|
| 34 | Text at the top | Used for new alarms. The volume setting applies to all alarms on Android. | New alarms start with these. Volume and quiet start apply to all alarms. (The code uses the quiet start for all of them too.) |
| 35 | Raise volume over | **Name:** Raise volume over. No line | **Name:** Start quietly. **Line:** "The alarm gets louder over this time instead of starting at full volume." |
| 36 | Alarm volume | A share of your phone's own volume, which still applies. | 100% is as loud as the alarm volume of your phone. |
| 37 | To dismiss | **Name:** To dismiss. No line | **Name:** To stop the alarm. **Line,** *shake or sum:* "Harder to do half asleep. Snoozing needs neither." |

## 5. Alarms: editor

| # | Control | Now | Proposed |
|---|---|---|---|
| 38 | Based on | **Name:** Based on. No line | **Name:** When. **Line,** *prayer chosen:* "Moves with this time from day to day." |
| 39 | Label | Label | **Name:** Name. **Line:** "Shown while it rings." |
| 40 | Snoozes allowed | – | *0:* "The alarm has no snooze button." *others:* "An alarm that nobody stops for 10 minutes snoozes by itself, until these are used up." |
| 41 | Use Hijri months | – | Follows your Hijri calendar settings. |

## 6. Home screen widget

| # | Control | Now | Proposed |
|---|---|---|---|
| 42 | Heading of the look | Appearance | Appearance of both widgets |
| 43 | Heading of the details | Show | What the widgets show |
| 44 | Background opacity | – | At 0% your wallpaper shows through. |

## 7. Fasting

| # | Control | Now | Proposed |
|---|---|---|---|
| 45 | Ask on the home screen | **Name:** Ask on the home screen. Asks each day outside your plan. Days of the plan count down to Maghrib without it. | **Name:** Ask if I am fasting. **Line:** "On days outside your plan, home asks you. After a yes it counts down to iftar." |
| 46 | Text about the reminders | These reminders come on the days of your plan. The iftar ones also come on other days when you answer yes. Quiet hours make them silent too. | They arrive on the days of your plan. The iftar reminders also arrive when you say on home that you are fasting. |

## 8. Athkar and counter

| # | Control | Now | Proposed |
|---|---|---|---|
| 47 | Morning ends at | – | Home offers the morning athkar from Fajr until then. |
| 48 | Evening starts at, Evening ends at | – | Home offers the evening athkar between these times. (One line for both) |
| 49 | Remind me after Fajr | **Name:** Remind me after Fajr. No line | **Name:** Morning athkar. **Line:** "Arrives after Fajr. A tap opens the athkar." |
| 50 | Remind me after Asr | **Name:** Remind me after Asr. No line | **Name:** Evening athkar. **Line:** "Arrives after Asr. A tap opens the athkar." |
| 51 | Their sound | – (nothing says where it comes from) | Sound and vibration are those of "All prayers" in the notification settings. |
| 52 | Start again each day | Morning and evening counts clear at Fajr. (In the code this is true for all athkar) | *on:* "The counts of all athkar clear at Fajr." *off:* "Counts stay until you choose Start again. The dhikr counter still clears at Fajr." |
| 53 | Settings button of the counter, for screen readers | Settings | Counter settings |
| 54 | Bookmark of an athkar list, for screen readers | Save / Remove from saved | Save these athkar / Remove from saved |

## 9. Quran

| # | Control | Now | Proposed |
|---|---|---|---|
| 55 | Remember where I stopped | **Name:** Remember where I stopped. Shows a button that returns to your last verse. | **Name:** Continue reading on the Quran page. **Line:** "Your place is kept either way. Home always has the button." |
| 56 | Keep the screen on while reading | – | Uses more battery. |
| 57 | Daily goal | Each verse counts once a day, after you stay on it for a moment. Only you see this. | Verses you read with Continue reading count, each once a day. Only you see this. |
| 58 | Page color: App | App | Same as the app |
| 59 | Go to, for screen readers | Go to | Go to a page or juz |

## 10. Language, look and calendar

| # | Control | Now | Proposed |
|---|---|---|---|
| 60 | Language | – | For the app, notifications and widgets. |
| 61 | 24-hour clock, now **Time format** (Same as phone, 12-hour clock (AM/PM), 24-hour clock) | – | "Shows 15:30." or "Shows 3:30 PM." |
| 62 | First day of the week | – | For calendars and lists of days. |
| 63 | Pure black | **Name:** Pure black (OLED). Turns pixels off in dark mode. | **Name:** Pure black. **Line:** "For dark mode. Can save battery on OLED screens." |
| 64 | Wallpaper colors | On Android 12 and later. (It is hidden on older phones) | Takes the colors of your wallpaper instead of the accent color below. |
| 65 | Progress bar thickness | – | For the bars and rings of the athkar and the Quran. |
| 66 | Animation speed | – | Higher is faster. There is no animation while your phone reduces motion. |
| 67 | Calendar, in the Hijri settings | **Choices:** Umm al-Qura · Fixed calendar. No line | **Choices:** Umm al-Qura (Saudi Arabia) · Fixed pattern. **Line:** "They can differ by a day or two." |
| 68 | Adjust by days | Use this if the month began on a different day where you live. | Use this if the month began on another day where you live. Ramadan, White Days and Hijri alarms move too. |

## 11. Make sure alarms ring

| # | Control | Now | Proposed |
|---|---|---|---|
| 69 | Text at the top | Reminders and alarms use Android's exact alarms and are restored after a restart. Some phones stop them unless the items below are allowed. | Some phones hold reminders and alarms back to save power. Allow everything here so that they arrive on time. |
| 70 | Notifications | Needed for reminders and the countdown. | Without this, no reminder, countdown or alarm screen can appear. |
| 71 | Exact alarms | Lets reminders arrive at the exact minute. | Without this, reminders and alarms can come late. |
| 72 | Buttons beside things only the phone can change | Open | Open settings |
| 73 | Reschedule everything now | **Name:** Reschedule everything now. No line | **Name:** Set everything again. **Line:** "Try this if something did not arrive. Your settings stay as they are." |
| 74 | Its message | {n} reminders and {n} alarms scheduled | {n} reminders and {n} alarms are set |
| 75 | List of what comes | Scheduled next · {n} registered with the system · Nothing is scheduled. | Coming up · {n} set on this phone · Nothing is set. |

## 12. Your data

| # | Control | Now | Proposed |
|---|---|---|---|
| 76 | Reset settings | Restores the defaults. Your location, language, alarms and bookmarks are kept. | Clears your fasting plan, time corrections, reminders and all other settings. Location, language, alarms and bookmarks stay. |
| 77 | A file that cannot be restored | That file is not an Ascend backup. (Also said about a backup from a newer version) | This file cannot be restored. Choose one made with Back up. If it comes from a newer Ascend, update first. |
| 78 | A restore or reset that could not start | The backup could not be saved. | Nothing was changed, because the way back could not be saved. Free some storage and try again. |
| 79 | An undo that failed | That file is not an Ascend backup. (Wrong in this place) | This could not be undone. |

## 13. Buttons and messages

| # | Control | Now | Proposed |
|---|---|---|---|
| 80 | Message about damaged settings | OK | Continue |
| 81 | Choosing a sound | Choose | Use this sound |
| 82 | Audio that could not be added | This audio file could not be added. | This file could not be added. Try another audio file. |
| 83 | Bells on home, for screen readers | Fajr · Sound · Today | The same, and what a tap does: "Change to Vibrate only" |

## 14. What stays as it is

- **Clear already:** theme, accent color, app icon, fonts, text sizes, notification
  icon and color, Hijri date, moon, city, sunrise in the list, lock screen, pop up,
  vibrate only, vibration patterns, snooze length, vibrate, repeat and its days,
  different times, test alarm, sort alarms, vibration while counting and its
  options, layout, readings, bookmarks, copy, share, back up, restore, undo.
- **Explained well enough:** silencing the phone during prayer, full-screen alarms,
  unrestricted battery, the phone maker's page, the error log.
- **Not touched:** the names, sources and notes of the fasting plan, forbidden
  prayer times, athkar and Quran, and the whole Qibla page.
- **Icon buttons:** each of the 32 has a name for screen readers. Lines 53, 54, 59
  and 83 make some of them more exact.

---

## 15. Where the control is the problem, not the text

Reading the code showed six places where better words are not enough. These would
change what the app does, so each needs your yes.

| | What happens today | What I suggest |
|---|---|---|
| **A** | "Full adhan" is offered although the app has no recording. You decided to hide it (D4). | Offer it only after a recording was added. Until then a line says: "To hear the adhan, add your own recording under Sound." "Silence the adhan" and the volume (13, 14) also appear only then. Whoever chose it already keeps it. |
| **B** | With "Full adhan" and your own recording, the reminder **15 minutes before** plays the whole recording too. It sounds as if the prayer had begun. | Play the recording only at prayer time, and the chime before and after. |
| **C** | "Reset to suggested for my region" also clears all your minute corrections and says nothing. | Keep the corrections, and offer Undo. |
| **D** | The notification page starts with the look of the countdown. What people come for, the reminder of each prayer, is far below. | Same page and design in another order: reminders, other times, quiet hours, countdown, look, sound. |
| **E** | On iPhone, "Raise volume over" does nothing, and for "Snoozes allowed" only 0 makes a difference. | Hide the first on iPhone. Make the second a switch there. |
| **F** | The dhikr counter clears every day even when "Start again each day" is off. | Leave it, and say so (line 52). |

## 16. Translations

The approved texts go into all 13 languages. I write the translations, so the 12
besides English **need a check by native speakers**. `TRANSLATIONS.md` lists
the changed texts per language for them.

A test opens every page in each language with larger text and fails if anything
is cut off. That screen readers get a line together with its control is tested in
English, on one control of each kind. TalkBack and VoiceOver themselves have not
been tried.
