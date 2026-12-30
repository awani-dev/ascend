---
name: Ascend
description: What comes next, then what to do now, on calm flat pages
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
    fontFamily: "Roboto"
    fontSize: "57px"
    fontWeight: 400
    lineHeight: 1.12
    letterSpacing: "-0.25px"
  page-title:
    fontFamily: "Roboto"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.35
    letterSpacing: "0px"
  title-large:
    fontFamily: "Roboto"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: 1.27
  title-medium:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 500
    lineHeight: 1.5
    letterSpacing: "0.15px"
  body-large:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0.5px"
  body-medium:
    fontFamily: "Roboto"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: "0.25px"
  label-medium:
    fontFamily: "Roboto"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.5px"
rounded:
  bar: "8px"
  badge: "12px"
  field: "16px"
  inner: "20px"
  card: "24px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  xxl: "24px"
components:
  card:
    backgroundColor: "{colors.surface-container}"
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
    backgroundColor: "the ground of its Hue"
    textColor: "the ink of its Hue"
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

Home answers two questions at a glance, also for the oldest user: when is the next prayer, and what is there to do now. The next prayer is always the first and the largest thing, every button has a word, and nothing has to be learned first.

Everything else stays calm. Pages are flat, standard Material components on soft tonal cards, with one main action. The app's own voice is small and repeated: bold titles, the eight-pointed star that divides the Quran, and thin outlined icons.

**Key Characteristics:**
- The next prayer first, then what to do now
- Depth from tone, never from shadow
- One font for the whole app, which the user can choose
- Outlined icons only, and those that name a thing have its colour
- The user picks accent, font, page colour and animation speed; the design must hold with all of them

## Colors

A deep green-teal by default, on surfaces tinted faintly towards it.

The tokens above are the default accent (seed `#2c6e63`). `ColorScheme.fromSeed` makes the rest. Users can pick blue, red, green, purple, black and white, pink, yellow, orange, brown or olive, any other hue from a line of 72 (`AccentWheel`), use the wallpaper's colour, or pure black (`#000000`) backgrounds.

### Primary
- **Primary** (`#006b5e`, dark `#83d5c5`): the one main action, the chosen item, progress, and the card of the next prayer on home.
- **Primary Container** (`#9ff2e1`): the current row, such as the next prayer in the whole day, and on home the athkar that are due.

### Neutral
- **Surface** (`#f4fbf8`, dark `#0e1513`): page, app bar and navigation bar.
- **Surface Container** (`#e9efec`, dark `#1b211f`): cards.
- **On Surface Variant** (`#3f4946`): help lines and secondary text.

### Pictures
- **The sky** has ten sets of three colours, from night to dusk, in `sky.dart`. Text on it is always white, and every colour is dark enough for that.
- **Sun** (`#ffd27a`), **Moon** (`#f4f1e6`) and **Kaaba Gold** (`#e0b252`) belong to their pictures and are never accents.

### Reading pages
The Quran can be read on the app's colours, on sepia (`#f7efdf` with `#2b2117`) or at night (`#1a1611` with `#e6d9c3`).

### Named Rules
**The Role Rule.** Pages use `Theme.of(context).colorScheme` roles. A fixed colour is allowed only in a drawn picture, in a preview of something outside the app, or in `lib/core/theme.dart`.

**The Same Sky Rule.** The sky, pictures and notifications keep their colours with every accent, black and white too.

**The Few Skies Rule.** The sky shows on the morning and evening athkar, on alarms and with the moon. Other pages use icons.

## Typography

**The Font:** the system font (Roboto on Android), or the one the user picked, for everything including titles and names
**Reading Fonts:** only for the text of the Quran and the Arabic of athkar. Amiri by default, or the user's choice

Sizes follow Material's type scale and grow with the system's text size.

### Hierarchy
- **Headline large** (32px, bold through `titleStyle`): the next prayer on home, with the time left beside it in 22px. Hours and minutes with their units, so it never looks like a time of day.
- **Page title** (700, 24px, 1.35): the title of every page.
- **Section heading** (700, 19px, 1.35): parts of a page and the titles of sheets, through `SectionHeading`. Cards of settings have a smaller one in the accent colour, `SettingsHeading`. Screen readers can jump between both.
- **Title large** (400, 22px, 1.27): important values.
- **Title medium** (500, 16px, 1.5): names in rows, cards and the main button.
- **Body large** (400, 16px, 1.5): reading text and empty pages.
- **Body medium** (400, 14px, 1.43): details and help lines.
- **Label medium** (500, 12px, 1.33): pills and small labels.

### Named Rules
**The One Font Rule.** Everything that is not a text to read is in the font chosen in the settings. Titles stand out by weight, not by another font: bold at 88% of the size, through `titleStyle`. `one_font_test.dart` checks the pages.

**The Still Number Rule.** Times and countdowns use `tabularFigures`, so they do not shift.

## Layout

- The steps are named in `Space` in `lib/core/tokens.dart`.
- Cards sit 16px from the edges. Gaps are mostly 4, 8, 12, 16 and 24px, and padding inside cards is mostly 16 or 20px.
- Content is at most 720px wide and centred (`ReadableWidth`, `ScrollPage`).
- Below 600px wide, five destinations are in a bottom bar, with Prayers in the middle. From 600px they move to a rail at the side.
- In a wide window the buttons of a bar, the plus and the arrow to the top stay at the content (`pageBar`, `AlignedBar`).
- In a window lower than 480px (`isLowWindow`) things stand beside each other.
- A title that does not fit goes on in a second line.
- A table that does not fit with large text becomes a list, where each entry names its own values (`MonthDays`).
- Titles scroll away with the page. The status bar leaves on scrolling down and returns on scrolling up, but stays for screen readers.
- List rows are at least 56px high.

## Elevation & Depth

There are no shadows. Elevation is 0 on cards, bars and search. Depth comes from the surface containers: page, card, then `surfaceContainerHigh` for what sits on a card. Pure black keeps the same steps, just far enough apart to see.

## Shapes

- **Cards** 24px, **items inside or between cards** mostly 20px, **text fields** 16px, **badges and pills** 12px, **progress bars** 8px or less.
- **The eight-pointed star** (`starPath`) carries surah numbers and progress. It fills when something is finished. As an outline with a ring in it, it is the gear of the settings.
- Days of a calendar have the corners of a badge. A track around a card-shaped switch has 28px, 4 more than the card in it.
- They are named in `Corners` in `lib/core/tokens.dart`. A number of its own is only for previews of things outside the app and for drawn pictures.

## Components

### Main button
Wide, calm and unmistakable. A primary card, at least 64px high, with an icon, a title, a detail line and an arrow. One on a page. It has a quieter form on the card colour.

### Buttons
Material's own: `FilledButton` for the main choice, `FilledButton.tonal` for a softer one, `TextButton` for the rest. Shapes and states are Material's defaults. All are at least 48px high. Buttons that fill the width are 56px for the main action and 48px beside it (`ButtonSize`).

### Rows that open a choice
Two small arrows (`choiceIcon`) at the end, for a sheet, a clock or a list. A row that opens another page has a chevron. A row with neither cannot be tapped. Rows of settings say below their name what is chosen now, never examples of what is inside (`SettingsLink`).

### Cards
Flat, 24px corners, no margin of their own, on `surfaceContainer`.

### Home
At the top today in both calendars, which opens the calendar, and the Qibla. Below stands the card of the next prayer (`NextPrayerCard`) in the primary colour: its name, the time left, how much of the wait has passed, and the city, which can be changed there. Its last line says when the prayer begins, or in a forbidden time until when there are no voluntary prayers. The card has the same height either way. These two always stand first. Then come the cards, in this order:

- the five prayers in rows at least 48 high, each with its bell, and the next one marked. A tap opens `/day`
- one row that is the athkar of the morning or evening, or after prayer, while they are due (`NowCard`), and the dhikr counter otherwise
- the time left of the day, from Fajr to Maghrib, or of the night (`DayPartCard`), with seconds. A ring fills until it ends, amber around a sun by day and violet around a moon by night
- Quran and Memorize side by side, or below each other above 1.15 times the text size

All but the list are at least 56 high (`HomeRow`). Where the screen has more room than home needs, everything on it grows by the same share, up to 1.35 times (`RoomyColumn`), so nothing stays empty below. The times are 18px. Only what is to do now has a coloured card.

Holding a card lifts it (`ArrangedCards`). The user can then move, hide and resize the cards until "Done". Meanwhile each card shows only its name and its buttons, within a primary outline, and an empty outlined place shows where the lifted one will go. The other cards glide aside.

A button never says the same as another one beside it.

### Calendar
The days of fasts are filled: Ramadan with the primary container, the recommended ones (`FastDay`) with the tertiary one. Today keeps its own colour, with a ring of that container around it when it is one of them. Holidays are small marks below the number. Below the grid is a legend with only the marks that occur in the month on show. A colour never speaks alone: screen readers hear the name of the fast with the date, and the details of the day say it too, with its hadith.

### Alarm editor
On top, and always in view unless the text is very large, is what comes out of it: the time in large digits, the date and how long until then. Below are three cards: when, on which days, and name and sound. What most alarms leave as it is lies folded under "More", which says in one line what is set there.

The common choices are chips and the rare ones wait behind a chip called "More". Numbers to choose from, such as minutes and days of a month, are a `ChoiceGrid` in rows of seven. Switching between kinds and back brings back what was chosen before.

### Icons
An icon that names a thing has the colour of that thing on every page (`lib/core/hues.dart`): Quran green, athkar rose, prayers teal, alarms orange, settings violet, reminders amber, memorizing blue. The times of the day go from blue at Fajr over amber to violet at Isha (`DayMoment`). An icon that does something, such as an arrow, close, share or undo in a bar, stays neutral, so that colour always means "this is what it is about". What is wrong is still red. Black and white as the accent leaves the icons black and white too. A test checks that each colour stands out at 3 to 1 with every accent.

### Badges
- **IconBadge:** a 40px square with a 24px icon, at the start of rows; 48px on the wide cards of home. Its colour is a `Hue`: a strong ink on a soft ground of the same colour.
- **StarBadge:** a 44px star with a number. Primary when finished.
- **ValuePill:** a short value, such as a count. A number alone needs its word: "19 athkar".

### Text fields
Outlined with 16px corners. Search is flat on `surfaceContainerHigh`.

### Navigation
Outlined icons with labels. Each has its own `Hue`, and the marker behind the icon of the open page has its ground. Icons never switch to filled ones.

### Empty pages
`EmptyState`: an 88px circle in a `Hue` with a 40px icon, one sentence, and a button if there is something to do. `EmptyState.place` where a place is needed first, `EmptyState.search` after a search that found nothing.

### The sky (signature)
A shader (`shaders/sky.frag`) with clouds, stars and hills. Each alarm that is on has the sky it will ring under (`AlarmSky`), standing still. The light is always at the end of the card, around the switch, and higher the nearer to noon. The words have the rest, where the sky stays dark enough for them. An alarm that is off is a plain card.

### Motion
From `lib/core/motion.dart`: 180, 280 and 450ms, `easeOutCubic`. Always through `Motion.of(context, …)`, which follows the user's speed and is instant with reduced motion.

## Do's and Don'ts

### Do:
- **Do** start from the pieces in `lib/core` (`ScrollPage`, `IconBadge`, `EmptyState`, `confirm`) before making a new one.
- **Do** check every screen in light, dark, pure black, black and white, Arabic, and the largest text.
- **Do** use start and end, not left and right, so layouts mirror.
- **Do** make touch targets at least 48px on Android and 44pt on iPhone.
- **Do** put one line of help under a control whose effect is not obvious.
- **Do** offer Undo after deleting, rather than asking first, where it can be undone. Counts can be taken back too.
- **Do** show a problem where it matters, and the way to solve it. What keeps alarms from being heard stands above the alarms.
- **Do** say what is missing beside a button that cannot be used yet.

### Don't:
- **Don't** add shadows, blur or glass effects.
- **Don't** use filled icons. A test checks this.
- **Don't** put the sky on more pages.
- **Don't** show a state by colour alone.
- **Don't** use points, rankings, promised rewards or warnings about a lost row of days.
- **Don't** restyle, shorten or decorate Quran and athkar texts in a way that changes them.
