/// The app icons to choose from. The names are those in the Android manifest
/// and in the iOS plugin; the colours come from tool/build_icons.ps1.
enum AppIcon {
  graphite(background: 0xFF16181D, peak: 0xFFFFFFFF, sun: 0xFFFFFFFF),
  cobalt(background: 0xFF1D4ED8, peak: 0xFFFFFFFF, sun: 0xFFBFD4FF),
  navy(background: 0xFF14213D, peak: 0xFFFFFFFF, sun: 0xFF7FB0FF),
  white(background: 0xFFFFFFFF, peak: 0xFF14213D, sun: 0xFF2563EB);

  new({required this.background, required this.peak, required this.sun});

  /// ARGB values.
  final int background;
  final int peak;
  final int sun;
}
