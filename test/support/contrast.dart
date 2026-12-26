import 'package:material_ui/material_ui.dart';

/// How far two colors are apart, from 1 to 21, as WCAG measures it.
double contrast(Color a, Color b) {
  final [dark, light] = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (light + 0.05) / (dark + 0.05);
}
