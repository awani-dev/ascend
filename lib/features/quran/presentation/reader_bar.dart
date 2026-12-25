import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/go_to_sheet.dart';
import 'package:ascend/features/quran/presentation/quran_text_settings.dart';
import 'package:material_ui/material_ui.dart';

const _height = 64.0;

/// With the status bar, which it lies behind.
double readerBarHeight(BuildContext context) =>
    _height + MediaQuery.paddingOf(context).top;

/// Font, size, layout and page colour, over the page that they change.
Future<void> showTextAndPage(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(context.l10n.textAndPage),
              const QuranTextSettings(),
            ],
          ),
        ),
      ),
    );

/// Lies over the top of the page and slides away while [visible] is false.
/// Belongs in a [Stack].
class SlidingReaderBar extends StatelessWidget {
  const new({
    required this.visible,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.at,
    required this.onGoTo,
    super.key,
  });

  final bool visible;
  final String title;
  final String subtitle;

  /// How far into the whole Quran, from 0 to 1.
  final double progress;

  /// The verse being read.
  final AyahRef Function() at;
  final ValueChanged<AyahRef> onGoTo;

  Future<void> _goTo(BuildContext context) async {
    final to = await showGoToSheet(context, at: at());
    if (to != null && context.mounted) onGoTo(to);
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    child: ExcludeFocus(
      excluding: !visible,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: Offset(0, visible ? 0 : -1.1),
          duration: Motion.of(context, Motion.short),
          curve: Motion.curve,
          child: _ReaderBar(
            title: title,
            subtitle: subtitle,
            progress: progress,
            onGoTo: () => unawaited(_goTo(context)),
            onSettings: () => unawaited(showTextAndPage(context)),
          ),
        ),
      ),
    ),
  );
}

class _ReaderBar extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onGoTo,
    required this.onSettings,
  });

  final String title;
  final String subtitle;

  /// How far into the whole Quran, from 0 to 1.
  final double progress;
  final VoidCallback onGoTo;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      height: readerBarHeight(context),
      color: theme.appBarTheme.backgroundColor,
      child: ReadableWidth(
        child: AppBar(
          toolbarHeight: _height - 3,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: displayFont(
                    theme.textTheme.titleLarge,
                  )?.copyWith(color: theme.colorScheme.onSurface, height: 1.2),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: l10n.goToPageOrJuz,
              onPressed: onGoTo,
              icon: const Icon(Icons.find_in_page_outlined),
            ),
            IconButton(
              tooltip: l10n.textAndPage,
              onPressed: onSettings,
              icon: const Icon(Icons.format_size_outlined),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: ExcludeSemantics(
              // The Quran runs from right to left.
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
