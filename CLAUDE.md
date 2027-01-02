# Ascend

A Flutter app for prayer times, alarms, Qibla and the Hijri calendar, for Android and iOS. It works without a network and must stay that way: no `INTERNET` permission, no analytics.

- [PLAN.md](PLAN.md): numbered decisions and their reasons. Read the ones on your topic before changing behaviour, and add one for each new decision.
- [DESIGN.md](DESIGN.md): colours, spacing, motion. [PRODUCT.md](PRODUCT.md): what the app is for.
- [README.md](README.md): for users. [DEVELOPMENT.md](DEVELOPMENT.md): setup, commands, permissions, and what to check on a phone.
- `docs/`: old plans and reviews. History only.

## Checks

```sh
dart format lib test tool
flutter analyze
flutter test
```

All three must be clean before a commit. How much to do before it:

- **Small** (looks, a text, one widget): analyze, the tests of what changed, and one picture with `tool/pictures.sh`.
- **Large** (logic, alarms, settings that are stored, Kotlin): also pictures in Arabic, Urdu and German with large text.
- Then stage and commit with `bash tool/ship.sh <message file>`, which runs all checks on a copy of what is staged. Do not run all tests right before it.
- **A new look**: show a picture or a sketch first, and build it after a yes.
- Search PLAN.md by topic. It is too long to read whole. Add a decision only if someone could later ask why.

`bash tool/phone.sh` builds a release and installs it on the phone. After changes to Kotlin, the manifest or dependencies, also build a release, run `tool/check_offline.sh` and open the app on a phone: tests use fakes for the phone.

## Structure

```
lib/core/                  used by several features: theme, formatting, page layout, settings controls
lib/core/services.dart     the only place that chooses implementations
lib/features/<feature>/    domain (pure Dart) <- data (SQLite, files), presentation (widgets, providers)
lib/platform/              the bridge to the phone, and the texts and colours sent over it
packages/ascend_native/    Kotlin and Swift. Messages are generated from pigeons/messages.dart
test/support/              fakes, a phone, and AppTester for whole pages
```

- `domain` never imports Flutter, `data` or `presentation`.
- Everything that rings or notifies goes through `Replanner`: it builds one `SchedulePlan`, and the phone replaces all it had. Never schedule anything directly.
- Settings are immutable. Change them with `ref.change((s) => s.copyWith(...))`. Each part has a file of its own. A new part must load from settings saved before it existed.

## Where things go

- A provider that several files use: the feature's `*_providers.dart`. One that a single file uses: in that file.
- A widget that several features use: `lib/core`, or `lib/core/controls` for rows of settings.
- A widget that one page uses: private, in the same file. Once a file grows past about 400 lines, move the parts that stand on their own into a file next to it.
- A `build` method that no longer fits on two screens becomes several small widgets. Plain lists, such as the routes or a page of settings, may stay long.

- The children of a `pageList` load one by one, and each is a stop of its own for screen readers. To share a few of them, write a function that returns a list, not a widget with a `Column`.

## Use what is there

| For | Use |
|---|---|
| A sheet from the bottom | `showSheet` with `PartSheet`, which has a title and "Done". `SheetBody` for anything else |
| One setting | `SettingRow` with a sheet or a page, or a ready one: `ChoiceTile`, `SliderTile`, `TimeTile`, `SettingSwitch` |
| A short message, also with an undo | `ScaffoldMessenger.of(context).say(...)` |
| A question before something is lost | `confirm` |
| A page that scrolls | `ScrollPage` with `pageList` |
| A page of settings | `SettingsColumn`. Its direct children matter: `SettingsHeading` and `SettingsBreak` start a new card, and a plain `Text` becomes a hint. Elsewhere use `HintText` |
| Loading, or data that cannot be read | `Unread` |
| Times, dates, numbers | `ref.formatter(context)`, so that digits and the clock follow the settings |
| Durations of animations | `Motion.of(context, ...)`, which respects reduced motion |
| Distances, corners, button sizes | `Space`, `Corners`, `ButtonSize` |
| Large text | `context.hasLargeText` |

## Conventions

- Say what is, in names: `isOpen`, `hasPlace`, `onChanged`. One name for one thing, everywhere.
- Comments give the reason, not what the code says. No commented-out code and no debug output.
- Every text is in all 13 files in `lib/l10n`. Run `flutter gen-l10n` afterwards, and check Arabic and Urdu, which run from right to left.
- After an `await`, check `mounted` before using `context` or `ref`.
- Ask before adding a dependency.
- Never edit generated files: `lib/l10n/gen`, `*.g.dart`, `Messages.g.kt`, `Messages.g.swift`.
- Alarms that are set already carry ids, request codes and stored JSON names. Changing one loses alarms after an update.
- The iOS code has never been compiled. Say so when you change it.

## Learning

- Corrected twice on the same thing, or told a lasting wish: propose a memory.
- The same steps done by hand three times: propose a skill or a script in `tool/`.
- At the end of a large task: name what is outdated in memories, skills and this file.
- Show the text first, and save it only after a yes. This file is public, so nothing personal goes in it.
