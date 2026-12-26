import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How long until [at], in words. The last minute counts as one.
String ringsInText(Formatter format, DateTime at, DateTime now) {
  final minutes = at.difference(now).startedMinutes;
  return format.l10n.ringsIn(format.timeLeft(minutes < 1 ? 1 : minutes));
}

/// How long until an alarm rings, kept up to date.
class RingsIn extends ConsumerWidget {
  const new(this.at, {this.style, super.key});

  final DateTime at;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    // Rebuilds once a minute, not once a second.
    final text = ref.watch(
      nowProvider.select((now) => ringsInText(format, at, now)),
    );
    return Text(text, style: style);
  }
}
