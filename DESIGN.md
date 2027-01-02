---
name: Ascend
description: What comes next, then the whole day, on calm flat pages
colors:
  primary: "#006b5e"
  on-primary: "#ffffff"
  primary-container: "#9ff2e1"
  on-primary-container: "#005046"
  secondary-container: "#cde8e1"
  on-secondary-container: "#334b46"
  surface: "#f4fbf8"
  surface-container-low: "#eff5f2"
  surface-container: "#e9efec"
  surface-container-high: "#e3eae7"
  surface-container-highest: "#dee4e1"
  on-surface: "#171d1b"
  on-surface-variant: "#3f4946"
  outline: "#6f7976"
  outline-variant: "#bec9c5"
  error: "#ba1a1a"
  dark-primary: "#83d5c5"
  dark-on-primary: "#003730"
  dark-surface: "#0e1513"
  dark-surface-container: "#1b211f"
  dark-on-surface: "#dee4e1"
  dark-on-surface-variant: "#bec9c5"
  sky-foreground: "#ffffff"
  sun: "#ffd27a"
  moon: "#f4f1e6"
  kaaba-gold: "#e0b252"
typography:
  display:
    fontFamily: "Inter"
    fontSize: "57px"
    fontWeight: 400
    lineHeight: 1.12
    letterSpacing: "-0.25px"
  page-title:
    fontFamily: "Inter"
    fontSize: "28px"
    fontWeight: 500
    lineHeight: 1.35
    letterSpacing: "0px"
  title-large:
    fontFamily: "Inter"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: 1.27
  title-medium:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 500
    lineHeight: 1.5
    letterSpacing: "0.15px"
  body-large:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0.5px"
  body-medium:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: "0.25px"
  label-medium:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.5px"
rounded:
  bar: "8px"
  badge: "12px"
  field: "16px"
  joint: "4px"
  inner: "16px"
  card: "16px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
components:
  card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.card}"
  main-button:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.title-medium}"
    rounded: "{rounded.card}"
    padding: "10px 16px"
    height: "64px"
  icon-badge:
    backgroundColor: "{colors.secondary-container}"
    textColor: "{colors.on-secondary-container}"
    rounded: "{rounded.badge}"
    size: "40px"
  value-pill:
    backgroundColor: "{colors.surface-container-highest}"
    textColor: "{colors.on-surface}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.badge}"
    padding: "4px 10px"
---

# Design System: Ascend

Recorded from the code on 25 December 2026. px means Flutter's logical pixels (dp, pt). The code in `lib/core` wins where this file has drifted.

## Overview

**Creative North Star: "What comes next"**

Home answers two questions at a glance, also for the oldest user: when is the next prayer, and when are the others. The next prayer is always the first and the largest thing, every button has a word, and nothing has to be learned first.

Everything else stays calm. Pages are flat, standard Material components on soft tonal cards, with one main action. The app's own voice is small and repeated: bold titles, the eight-pointed star, and thin outlined icons.

**Key Characteristics:**
- The next prayer first, then the whole day
- One setting is one row, and its choice is in a sheet
- Depth from tone; only what floats above the page has a shadow
- One font for the whole app: Inter, Cairo for Arabic and Urdu, or one the user adds
- Outlined icons only, all in the colours of the accent
- The user picks accent, font and animation speed; the design must hold with all of them

## Colors

A deep green-teal by default, on surfaces tinted faintly towards it.

The tokens above are the default accent (seed `#2c6e63`). `ColorScheme.fromSeed` makes the rest. Users can pick blue, red, green, purple, black and white, pink, yellow, orange, brown or olive, any other hue from a ring of 72 (`AccentWheel`), use the wallpaper's colour, or pure black (`#000000`) backgrounds.

### Primary
- **Primary** (`#006b5e`, dark `#83d5c5`): the one main action, the chosen item, progress, and the card of the next prayer on home.
- **Primary Container** (`#9ff2e1`): what floats, which is the bar and the plus.
- **Secondary Container**: the marked row, such as the next prayer, and icons at the start of rows.

### Neutral
- **Surface** (`#f4fbf8`, dark `#0e1513`): cards and rows.
- **Surface Container** (`#e9efec`, dark `#1b211f`): page and app bar. With pure black the two change places, so that the page is black.
- **On Surface Variant** (`#3f4946`): help lines and secondary text.

### Pictures
- **The sky** has ten sets of three colours, from night to dusk, in `sky.dart`. Text on it is always white, and every colour is dark enough for that.
- **Sun** (white, and `#ffd27a` around it near the horizon), **Moon** (`#f4f1e6`) and **Kaaba Gold** (`#e0b252`) belong to their pictures and are never accents.

### Named Rules
**The Role Rule.** Pages use `Theme.of(context).colorScheme` roles. A fixed colour is allowed only in a drawn picture, in a preview of something outside the app, or in `lib/core/theme.dart`.

**The Same Sky Rule.** The sky, pictures and notifications keep their colours with every accent, black and white too.

**The Few Skies Rule.** The sky shows on the next prayer, on alarms and with the moon. Other pages use icons.

## Typography

**The Font:** Inter, or Cairo in Arabic and Urdu, for everything including titles and names. Each fills in the letters the other lacks (`appFonts`). The user can add a font file of their own, which then comes first

Sizes follow Material's type scale and grow with the system's text size.

### Hierarchy
- **Headline large** (32px, medium through `titleStyle`): the next prayer on home, with the time left beside it in 22px. Hours and minutes with their units, so it never looks like a time of day.
- **Page title** (500, 28px, 1.29): the title of every page. Large text makes it at most 1.15 times larger.
- **Heading of a group** (600, 14px, in the accent colour): the name above cards and rows on every page, through `SettingsHeading`.
- **Title of a sheet** (500, 22px, 1.27): through `SectionHeading`. Screen readers can jump between both.
- **Title large** (400, 22px, 1.27): important values.
- **Title medium** (500, 16px, 1.5): names in cards and the main button.
- **Body large** (400, 16px, 1.5): rows, reading text and empty pages. Emphasized (500) for the five prayers.
- **Body medium** (400, 14px, 1.43): details and help lines.
- **Label medium** (500, 12px, 1.33): pills and small labels.

### Named Rules
**The One Font Rule.** Everything is in the font chosen in the settings. Titles stand out by weight, not by another font: the emphasized styles of Expressive, medium from 22px and bold below, through `titleStyle`. `one_font_test.dart` checks the pages.

**The Still Number Rule.** Times and countdowns use `tabularFigures`, so they do not shift.

## Layout

- The steps are named in `Space` in `lib/core/tokens.dart`.
- Cards sit 16px from the edges. Gaps are mostly 4, 8, 12, 16 and 24px, and padding inside cards is mostly 16 or 20px.
- Content is at most 720px wide and centred (`ReadableWidth`, `ScrollPage`).
- Below 600px wide, three destinations are in a bottom bar: Prayers, Alarms and Settings. From 600px they move to a rail at the side.
- In a wide window the buttons of a bar, the plus and the arrow to the top stay at the content (`pageBar`, `AlignedBar`).
- In a window lower than 480px (`isLowWindow`) things stand beside each other.
- A title that does not fit goes on in a second line.
- A table that does not fit with large text becomes a list, where each entry names its own values (`MonthDays`).
- Titles scroll away with the page. The status bar leaves on scrolling down and returns on scrolling up, but stays for screen readers.
- List rows are at least 56px high.

## Elevation & Depth

Elevation is 0 on cards and search. Depth comes from the surface containers: page, card, then `surfaceContainerHighest` for what sits on a card. Pure black keeps the same steps, just far enough apart to see. Only what floats above a page that scrolls has Material's shadow: the navigation bar and floating buttons.

## Shapes

- **Cards**, **items inside them** and **text fields** 16px, **where two rows meet** 4px, **badges and pills** 12px, **progress bars** 8px or less.
- **The eight-pointed star** as an outline with a ring in it is the gear of the settings.
- Days of a calendar have the corners of a badge.
- They are named in `Corners` in `lib/core/tokens.dart`. A number of its own is only for previews of things outside the app and for drawn pictures.

## Components

### Main button
Wide, calm and unmistakable. A primary card, at least 64px high, with an icon, a title, a detail line and an arrow. One on a page. It has a quieter form on the card colour.

### Buttons
Buttons are those of Material 3 Expressive (`StyleVariant.material3Expressive` in the theme): round, with corners that change under the finger. Leave their shape alone, or that is lost. A switch that is on has a check on its thumb.

Material's own: `FilledButton` for the main choice, `FilledButton.tonal` for a softer one, `TextButton` for the rest. Shapes and states are Material's defaults. All are at least 48px high. Buttons that fill the width are 56px for the main action and 48px beside it (`ButtonSize`).

### Rows of settings
One setting is one row (`SettingRow`): the name at the start, what is chosen now at the end, or below where it does not fit. Two small arrows (`choiceIcon`) open a sheet, a chevron opens a page, and a switch changes at once. A row with none of these cannot be tapped. A row says what is chosen, never examples of what is inside. Rows that belong together share a card, with a line between them (`SettingsColumn`).

A control that needs room never stands on the page itself: sliders (`SliderTile`), numbers (`NumberTiles`), choices (`ChoiceTile`), sounds and fonts are in the sheet of their row.

### Sheets
`showSheet` with a `PartSheet`: a title, one line that explains it, the choice, and "Done" over the whole width. A change counts at once, so "Done" only closes it. A sheet holds one part of a page. What has several parts is a page.

### Groups of rows
`RowGroup` is the segmented list of Expressive: each row has a ground of its own, 2 apart. The outer corners are 16 and the inner ones 4. A row opens to 16 all around while it is pressed, and while it is the marked one, which is on `secondaryContainer`. A row is at least 56 high.

### One of a few

`ConnectedButtons` is the connected button group of Expressive: 40 high, 2 apart, inner corners of 8. The chosen one is round and on `secondary`, a pressed one has inner corners of 4.

### Progress

A number to change in steps is one connected group over the whole width (`StepButtons`): minus and plus round at the ends, sharper under the finger, and the number between them moves the way it changes. Where a slider shows a range, the same buttons stand at its ends.

`WavyLine` and `WavyRing` are the wavy indicators of Expressive. The wave moves on by its own length each second. It is flat in the first tenth and the last twentieth, and stands still with reduced motion. They are always next to words that say the same.

### Cards
Flat, 16px corners, no margin of their own, on `surface`.

### Home
At the top stands today in both calendars, in a tonal card with a calendar icon that opens the calendar, and the Qibla beside it. Below is the card of the next prayer (`NextPrayerCard`) on the sky of this minute: what it counts to and when, the city, which can be changed there, the name, the time left and how much of the wait has passed. Between the adhan and the iqama it counts to the iqama. Under the words is a narrow strip of open sky, which the sun crosses from its rise to its setting. The last line (`ForbiddenTimesLine`), on the hills, is the only place on home that speaks of the forbidden times, and leads to their explanation.

Then comes the time left of the day, from Fajr to Maghrib, or of the night (`DayPartCard`): a ring that fills, how long is left with seconds, and at the end when that is, like the rows below it. It is as high as a row of two lines.

Last is one day (`DayTimes`). Arrows and a swipe lead to the one before and after. The five prayers are in one group of rows. Below the month and sharing are sunrise, Duha, midnight and the last third of the night as tiles, two in a row and one with large text (`OtherTimes`), which can be turned off in the settings. Every prayer is a row at least 48 high with its symbol, its iqama and its bell, and the next prayer is marked by its ground and by the scalloped shape of its symbol. A tap on a row opens the page of that prayer, a tap on the bell changes the bell. The tile of a time that comes before the next prayer is marked in the same way.

On a phone 831 high everything up to Isha is in view without scrolling.

### The page of a prayer
On top, as in the alarm editor, when it is next, in large digits, with the day, the time left and the iqama. Below are cards with rows: reminders, then iqama and silence, then the correction of its time. What is the same for all prayers says so, and the last row goes back to it.

A button never says the same as another one beside it.

### Forbidden times
On top is the answer for now, on `primaryContainer`: a check or a stop in a large shape, one sentence, and the day from Fajr to Isha as a line (`ForbiddenBar`), thick where voluntary prayers are allowed and thin where not. Then the five times as rows like those of home, with the one that passes now marked. Each kind of prayer is a row that says who allows it, and its sheet has the note and the hadith.

### Appearance
The theme is chosen by pictures of home in its real colours (`ThemePicker`). Colours to pick are in even rows over the whole width (`EvenRows`), and the chosen one grows into the scalloped shape (`PickerDot`). An accent shows its colour above two of the shades the app makes of it. Any other colour comes from a ring to turn (`HueRing`), parted by a handle like that of Material's slider, around a scalloped shape in the picked colour with its name. Below it are the same pictures of home in light and dark. The themes, the colours and the app icon are the only controls that stand on a page of settings, as they have to be seen to be chosen.

### Calendar
The days of fasts are filled: Ramadan with the primary container, the recommended ones (`FastDay`) with the tertiary one. Today keeps its own colour, with a ring of that container around it when it is one of them. Holidays are small marks below the number. Below the grid is a legend with only the marks that occur in the month on show. A colour never speaks alone: screen readers hear the name of the fast with the date, and the details of the day say it too, with its hadith.

### Alarm editor
On top, and always in view unless the text is very large, is what comes out of it: the time in large digits, the date and how long until then. Below are three cards: when, on which days, and name and sound. What most alarms leave as it is lies folded under "More", which says in one line what is set there.

The common choices are chips and the rare ones wait behind a chip called "More". Numbers to choose from, such as minutes and days of a month, are a `ChoiceGrid` in rows of seven. Switching between kinds and back brings back what was chosen before.

### Widgets
Each has a style of its own. **Tiles** are like the rows of home: 2px gaps, 6px corners where tiles meet, and the corners of the phone's widgets outside. The next prayer is a tile in `primary`, round on every side, and its symbol lies in the scalloped shape. The time left is on `primaryContainer`. **Shape** is one cookie with 12 sides in `primaryContainer` with the next prayer inside, alone or beside the day. The opacity the user chose applies to the grounds, never to the tile of the next prayer or to what is on `primaryContainer` inside a widget. `home_widget_preview.dart` and `WidgetViews.kt` draw the same and change together.

### Icons
Icons take their colour from the accent, by what they do and not by what they are about. At the start of a row or on an empty page they stand on `secondaryContainer`, the next prayer's symbol on `primary`. A bell that sounds or vibrates is `primary`, and one that is silent is grey. An icon that does something, such as an arrow, close, share or undo in a bar, stays neutral. Red is only for what is wrong. A test checks that they stand out at 3 to 1 with every accent.

### Badges
- **IconBadge:** a 40px circle with a 24px icon, at the start of rows, always `onSecondaryContainer` on `secondaryContainer`.
- **ValuePill:** a short value, such as a count. A number alone needs its word.

### Text fields
Outlined with 16px corners. Search is flat on `surfaceContainerHigh`.

### Navigation
The bar is the floating toolbar of Material 3 Expressive (`FloatingBar`), 64 high and 16 above the edge, in its vivid colours: `primaryContainer`, and `surfaceContainer` for the open page. The open page has a pill with its icon and name, which grows with a spring. The others show only their icon; a long press and screen readers tell their names. Icons are outlined and never switch to filled ones. Pages scroll below the bar and leave room for it at their end (`ScrollPage` does so by itself). Its words grow to at most 1.3 times. From 600 wide Material's rail at the side takes its place, with all names.

### Empty pages
`EmptyState`: an 88px scalloped shape (`MaterialShapes.cookie9Sided`) of `secondaryContainer` with a 40px icon, one sentence, and a button if there is something to do. `EmptyState.place` where a place is needed first, `EmptyState.search` after a search that found nothing.

### The sky (signature)
A shader (`shaders/sky.frag`) with clouds, stars and hills, drawn by `SkyView` and standing still. Home has the sky of this minute, with the sun on its way across: a white disc without a hard edge (`paintSun`), in air so bright that it looks white too, and golden near the horizon. Each alarm that is on has the sky it will ring under, with the light at the end of the card, around the switch, and higher the nearer to noon. Where there are words the sky stays dark enough for them, 4.5 to 1 for small text and 3 to 1 for the large name and time left, which a test checks for every half hour. Below the words the light is free. An alarm that is off is a plain card.

### Motion
What moves goes a little too far and settles (`Motion.spring`), such as another day or month. Colours and fading never do.

From `lib/core/motion.dart`: 180, 280 and 450ms, along the springs of Expressive that Flutter has in `Springs`. Always through `Motion.of(context, …)`, which follows the user's speed and is instant with reduced motion.

## Do's and Don'ts

### Do:
- **Do** start from the pieces in `lib/core` (`ScrollPage`, `IconBadge`, `EmptyState`, `confirm`) before making a new one.
- **Do** check every screen in light, dark, pure black, black and white, Arabic, and the largest text.
- **Do** use start and end, not left and right, so layouts mirror.
- **Do** make touch targets at least 48px on Android and 44pt on iPhone.
- **Do** put one line of help under a control whose effect is not obvious.
- **Do** offer Undo after deleting, rather than asking first, where it can be undone.
- **Do** show a problem where it matters, and the way to solve it. What keeps alarms from being heard stands above the alarms.
- **Do** say what is missing beside a button that cannot be used yet.

### Don't:
- **Don't** add blur or glass effects, or a shadow to what does not float.
- **Don't** use filled icons. A test checks this.
- **Don't** put the sky on more pages.
- **Don't** give a kind of thing a colour of its own. The accent and the sky are the only colours.
- **Don't** show a state by colour alone.
- **Don't** use points, rankings, promised rewards or warnings about a lost row of days.
- **Don't** change the words of a hadith, or leave out its source.
