import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The current font. Opens a list where each font shows [sample] in itself.
class FontTile<T extends AppFont> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.fonts,
    required this.sample,
    required this.onChanged,
    this.isArabic = true,
    this.hint,
    super.key,
  });

  final String label;
  final T value;

  /// The first one is the default.
  final List<T> fonts;
  final String sample;
  final bool isArabic;
  final String? hint;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(value.label ?? context.l10n.phoneFont),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ResetButton(
          label: label,
          isDefault: value == fonts.first,
          onReset: () => onChanged(fonts.first),
        ),
        choiceIcon,
      ],
    ),
    onTap: () async {
      final picked = await showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _FontSheet(
          label: label,
          value: value,
          fonts: fonts,
          sample: sample,
          isArabic: isArabic,
          hint: hint,
        ),
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// Every font in its own letters. Closes with the one that was tapped.
class _FontSheet<T extends AppFont> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.fonts,
    required this.sample,
    required this.isArabic,
    required this.hint,
  });

  final String label;
  final T value;
  final List<T> fonts;
  final String sample;
  final bool isArabic;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(
              label,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            if (hint case final hint?)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Text(
                  hint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            for (final font in fonts) ...[
              _FontOption(
                name: [
                  font.label ?? l10n.phoneFont,
                  if (font == fonts.first) l10n.defaultLabel,
                ].join(' · '),
                sample: Text(
                  sample,
                  textDirection: isArabic ? TextDirection.rtl : null,
                  style: isArabic
                      ? fontStyle(font, 26, height: 1.8)
                      : TextStyle(fontFamily: font.family, fontSize: 18),
                ),
                selected: font == value,
                onTap: () => Navigator.of(context).pop(font),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _FontOption extends StatelessWidget {
  const new({
    required this.name,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Widget sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = selected ? colors.onPrimaryContainer : colors.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerHigh,
        borderRadius: Corners.inner,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                    if (selected) Icon(Icons.check_outlined, color: color),
                  ],
                ),
                DefaultTextStyle.merge(
                  style: TextStyle(color: color),
                  child: sample,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
