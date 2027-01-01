import 'dart:async';

import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/open_link.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The hadith in one line. Its book tells the grade, and a tap opens it.
class HadithButton extends ConsumerWidget {
  const new bukhari(this.number, {super.key}) : isMuslim = false;
  const new muslim(this.number, {super.key}) : isMuslim = true;

  final int number;
  final bool isMuslim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reference = isMuslim
        ? HadithReference.muslim(number)
        : HadithReference.bukhari(number);
    final source = context.languageCode == 'ar'
        ? '${isMuslim ? 'صحيح مسلم' : 'صحيح البخاري'}، برقم $number'
        : 'Sahih ${isMuslim ? 'Muslim' : 'al-Bukhari'} $number';
    return Tooltip(
      message: context.l10n.openSource,
      child: TextButton.icon(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => unawaited(openLink(context, ref, reference.link)),
        icon: const Icon(Icons.verified_outlined, size: 20),
        label: Text(ref.formatter(context).digits(source)),
      ),
    );
  }
}
