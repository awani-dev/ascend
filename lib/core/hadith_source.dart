import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How sure a hadith is and who says so, a link to it, and [source], the note
/// that names the book.
class HadithSource extends ConsumerWidget {
  const new({
    required this.source,
    required this.reference,
    this.isCentered = false,
    super.key,
  });

  final String source;
  final HadithReference reference;
  final bool isCentered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: isCentered ? .center : .start,
      spacing: 4,
      children: [
        Wrap(
          alignment: isCentered ? .center : .start,
          crossAxisAlignment: .center,
          spacing: 8,
          runSpacing: 4,
          children: [
            ValuePill(
              gradeText(context, reference),
              icon: Icons.verified_outlined,
            ),
            if (reference.isCompanion) ValuePill(context.l10n.companionWords),
            Tooltip(
              message: context.l10n.openSource,
              child: TextButton.icon(
                onPressed: () => unawaited(openSource(context, ref, reference)),
                icon: const Icon(Icons.open_in_new_outlined, size: 18),
                label: Text(reference.link.split('/').first),
              ),
            ),
          ],
        ),
        Text(
          ref.formatter(context).digits(source),
          textAlign: isCentered ? .center : null,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Such as "Sahih (authentic) · al-Albani".
String gradeText(BuildContext context, HadithReference reference) => [
  switch (reference.grade) {
    HadithGrade.sahih => context.l10n.gradeSahih,
    HadithGrade.hasan => context.l10n.gradeHasan,
  },
  if (context.readsArabic) reference.by.arabic else reference.by.latin,
].join(' · ');

/// Leaves for the browser. The app itself never goes online.
Future<void> openSource(
  BuildContext context,
  WidgetRef ref,
  HadithReference reference,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final noBrowser = context.l10n.noBrowser;
  try {
    await ref.read(servicesProvider).device.openLink(reference.link);
  } on PlatformException {
    messenger.say(noBrowser);
  }
}
