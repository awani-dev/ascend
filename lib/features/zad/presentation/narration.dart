import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The words of the Prophet ﷺ, never without where they are reported.
class Narration extends ConsumerWidget {
  const new({required this.text, required this.source, super.key});

  final String text;
  final String source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: context
                .titleFont(theme.textTheme.titleLarge)
                ?.copyWith(height: 1.6, fontWeight: FontWeight.w400),
          ),
          Text(
            ref.formatter(context).digits(source),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
