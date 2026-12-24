/// The app icon: a shape in a colour, one of those tool/build_icons.ps1 makes.
class const AppIcon(final AppIconShape shape, final AppIconColor color) {
  /// The icon called [name], or null if there is none.
  static AppIcon? named(String? name) =>
      values.where((icon) => icon.name == name).firstOrNull;

  /// The first is the default.
  static final List<AppIcon> values = [
    for (final shape in AppIconShape.values)
      for (final color in AppIconColor.values) AppIcon(shape, color),
  ];

  /// As in the Android manifest and the asset catalog of iOS.
  String get name => '${shape.name}_${color.name}';

  @override
  bool operator ==(Object other) =>
      other is AppIcon && other.shape == shape && other.color == color;

  @override
  int get hashCode => Object.hash(shape, color);
}

/// Colours as ARGB values.
enum AppIconColor {
  black(background: 0xFF000000, main: 0xFFFFFFFF, accent: 0xFFFFFFFF),
  graphite(background: 0xFF16181D, main: 0xFFFFFFFF, accent: 0xFF7FB0FF),
  cobalt(background: 0xFF1D4ED8, main: 0xFFFFFFFF, accent: 0xFFBFD4FF),
  navy(background: 0xFF14213D, main: 0xFFFFFFFF, accent: 0xFF7FB0FF),
  emerald(background: 0xFF065F46, main: 0xFFFFFFFF, accent: 0xFFA7F3D0),
  white(background: 0xFFFFFFFF, main: 0xFF14213D, accent: 0xFF2563EB);

  new({required this.background, required this.main, required this.accent});

  final int background;
  final int main;
  final int accent;
}

enum AppIconShape {
  dome([
    IconPart(
      'M 284 646 C 260.2 646 242 622.2 242 560 C 242 430 336 320 512 250 '
      'C 688 320 782 430 782 560 C 782 622.2 763.8 646 740 646 Z',
    ),
    IconPart(
      'M 264 692 L 760 692 C 772.2 692 782 701.8 782 714 L 782 744 '
      'C 782 756.2 772.2 766 760 766 L 264 766 C 251.8 766 242 756.2 242 744 '
      'L 242 714 C 242 701.8 251.8 692 264 692 Z',
      isAccent: true,
    ),
  ]),
  crescent([
    IconPart(
      'M 560 226 C 441.3 203.6 320.9 255.6 255.8 357.4 '
      'C 190.7 459.2 194 590.3 264.1 688.6 '
      'C 334.2 787 457.1 832.9 574.5 804.6 '
      'C 691.9 776.3 780.4 679.5 798 560 C 750 663.6 634.7 718 524.2 689.1 '
      'C 413.7 660.3 339.8 556.5 348.6 442.6 '
      'C 357.4 328.8 446.4 237.5 560 226 Z',
    ),
    IconPart(
      'M 764 372 C 764 425 721 468 668 468 C 615 468 572 425 572 372 '
      'C 572 319 615 276 668 276 C 721 276 764 319 764 372 Z',
      isAccent: true,
    ),
  ]),
  gateway([
    IconPart(
      'M 276 744 L 276 528 C 276 404 384 320 512 252 '
      'C 640 320 748 404 748 528 L 748 744',
      width: 88,
    ),
    IconPart(
      'M 404 788 L 404 568 C 404 496 456 448 512 412 '
      'C 568 448 620 496 620 568 L 620 788 Z',
      isAccent: true,
    ),
  ]),
  star([
    IconPart(
      'M 502.1 162.1 C 507.5 156.7 516.5 156.7 521.9 162.1 L 617.4 257.6 '
      'L 752.4 257.6 C 760.1 257.6 766.4 263.9 766.4 271.6 L 766.4 406.6 '
      'L 861.9 502.1 C 867.3 507.5 867.3 516.5 861.9 521.9 L 766.4 617.4 '
      'L 766.4 752.4 C 766.4 760.1 760.1 766.4 752.4 766.4 L 617.4 766.4 '
      'L 521.9 861.9 C 516.5 867.3 507.5 867.3 502.1 861.9 L 406.6 766.4 '
      'L 271.6 766.4 C 263.9 766.4 257.6 760.1 257.6 752.4 L 257.6 617.4 '
      'L 162.1 521.9 C 156.7 516.5 156.7 507.5 162.1 502.1 L 257.6 406.6 '
      'L 257.6 271.6 C 257.6 263.9 263.9 257.6 271.6 257.6 L 406.6 257.6 Z '
      'M 388 690 L 388 524 C 388 436 444 376 512 330 '
      'C 580 376 636 436 636 524 L 636 690 Z',
    ),
  ]);

  new(this.parts);

  /// On a canvas of [size] units.
  final List<IconPart> parts;

  static const double size = 1024;
}

/// Part of a shape. [path] is in the notation of SVG, with only absolute M, L,
/// C and Z. Filled, or drawn as a line where it has a [width].
class const IconPart(
  final String path, {
  final double? width,
  final bool isAccent = false,
});
