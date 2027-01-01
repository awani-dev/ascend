# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Muslims of any age and technical skill, in 13 languages, including Arabic and Urdu from right to left. When needs conflict, the least technical and the oldest users come first: plain words, large text and simple screens before power features.

The jobs that matter most:

1. See the next prayer and the time left.
2. Get woken for Fajr by an alarm that really rings.
3. Find the Qibla.

## Product Purpose

Ascend is an offline prayer companion: prayer times with the iqama of the user's mosque, reminders and alarms tied to prayers, Qibla, and the Hijri calendar with the days of fasts. The Quran, athkar, dhikr counter and memorizing were removed on purpose, see 228 in `PLAN.md`.

It succeeds when the times are right, the alarms ring, and the next thing to do is clear at a glance.

## Positioning

Everything is calculated and stored on the phone. The Android release cannot use the network at all, because it does not hold the `INTERNET` permission.

## Operating Context

- Opened many times a day, often for a few seconds: before a prayer, on waking for Fajr, after a prayer.
- Used in the dark, outdoors, with one hand, and through notifications, widgets and the lock screen without opening the app.

## Capabilities and Constraints

- Flutter, with Kotlin and Swift for alarms, notifications, widgets and sensors.
- Android runs on a real phone. **The iOS code has never been compiled**, because there is no Mac. Designs should suit both, but nothing on iOS may be called tested.
- Today the app has no internet permission, no accounts and no ads. A design that needs one of these is a product decision, not a design choice.
- Hijri dates follow Umm al-Qura with a manual offset. Prayer times are calculations, and a mosque may differ.
- No adhan recording is included.
- Ten of the translations were not reviewed by native speakers. New texts need all 13 languages, see `TRANSLATIONS.md`.
- Decisions and their reasons are in `PLAN.md`. Check it before undoing something that looks odd.

## Brand Commitments

- Name: Ascend. Where people look for apps, such as GitHub and a store, the title is "Ascend: Prayer Times". Below the icon and in the app it is only "Ascend", as a longer name is cut off there.
- Voice: one sentence where possible, everyday words, what happens and why it matters, never the label again. See `docs/WORDING.md`.
- The app icon has four shapes in six colours; the black dome is the default. Sources are in `design/icon`.

## Evidence on Hand

- Reference images of home and the calendar: `test/widget/goldens`.
- Sources of the data: `tool/sources`, `assets/licenses`.
- A walkthrough as a first-time user, with findings: section 5 of `docs/AUDIT.md`.
- There are no testimonials, user numbers or reviews. Do not invent any.

## Product Principles

1. **No pressure.** No points, rankings, promised rewards, lost-streak warnings or tracking of whether someone prayed. Confirmed as unbreakable.
2. **Texts stay authentic and unaltered.** A hadith, such as those of the fasts in the calendar, is told truly and with its source. Confirmed as unbreakable.
3. **Say what is true.** If an alarm may not ring or a time is an estimate, the app says so.
4. **One clear next step.** A page has one main action.
5. **Nothing is forced.** Whoever does not start a feature sees the app almost as it was.

## Accessibility & Inclusion

- Screen readers, the largest system text and reduced motion are supported and must stay so.
- Everything mirrors in right-to-left languages.
- States can be told apart without colour.
- Physical tasks, such as shaking to stop an alarm, have an alternative.
- No formal standard, such as WCAG 2.2 AA, has been chosen yet.
