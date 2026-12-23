import 'package:ascend/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How long until an alarm rings, kept up to date.
class RingsIn extends ConsumerWidget {
  const new(this.at, {this.style, super.key});

  final DateTime at;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuilds once a minute, not once a second.
    final minutes = ref.watch(
      nowProvider.select((now) => (at.difference(now).inSeconds / 60).ceil()),
    );
    final format = ref.formatter(context);
    return Text(
      context.l10n.ringsIn(format.timeLeft(minutes < 1 ? 1 : minutes)),
      style: style,
    );
  }
}
