import 'package:material_ui/material_ui.dart';

/// The measures of the design. DESIGN.md names the same steps. Colours, type
/// and buttons live in `theme.dart`, time in `motion.dart`.

/// Distances between and inside things.
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;

  /// Around the cards of a page.
  static const page = EdgeInsets.symmetric(horizontal: lg);

  /// Around the content of a sheet, under its handle.
  static const sheet = EdgeInsets.fromLTRB(xl, 0, xl, xl);
}

/// Round corners, by what they belong to.
abstract final class Corners {
  /// Progress bars, dots and other thin marks. It is more than half of their
  /// height, so their ends are round.
  static const bar = BorderRadius.all(Radius.circular(8));

  /// Badges, pills and the days of a calendar.
  static const badge = BorderRadius.all(Radius.circular(12));

  /// Fields to write in, and names that can be tapped.
  static const field = BorderRadius.all(Radius.circular(16));

  /// What lies inside a card, or in a list without one.
  static const inner = BorderRadius.all(Radius.circular(20));
  static const card = BorderRadius.all(Radius.circular(24));

  /// Around things with the corners of a card, 4 away from them.
  static const track = BorderRadius.all(Radius.circular(28));
}

/// The least size of buttons that fill the width.
abstract final class ButtonSize {
  /// The main action of a page or sheet.
  static const main = Size.fromHeight(56);

  /// The ones beside it.
  static const other = Size.fromHeight(48);
}

/// The arrows at the end of a row that opens a choice, so that nobody takes
/// the row for plain text.
const choiceIcon = Icon(Icons.unfold_more_outlined);
