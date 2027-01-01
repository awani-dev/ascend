import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension AccuracyWords on AppLocalizations {
  String accuracyGrade(Accuracy? accuracy) => switch (accuracy) {
    null => accuracyUnknown,
    Accuracy.low => accuracyLow,
    Accuracy.medium => accuracyMedium,
    Accuracy.high => accuracyHigh,
  };
}

/// A sign, a name and what it means. The page measures its height before it is
/// laid out, and a [ListTile] gives too little when large text wraps.
class TrustRow extends StatelessWidget {
  const new({
    required this.leading,
    required this.title,
    required this.text,
    this.isWarning = false,
    this.onTap,
    super.key,
  });

  final Widget leading;
  final String title;
  final String text;
  final bool isWarning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isWarning ? colors.onErrorContainer : null;
    return MergeSemantics(
      child: Material(
        color: isWarning ? colors.errorContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 16,
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: color ?? colors.onSurfaceVariant),
                  child: SizedBox(width: 24, child: leading),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: color,
                        ),
                      ),
                      Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: color ?? colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_outlined,
                    color: colors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three bars, as for the strength of a signal.
class SignalBars extends StatelessWidget {
  const new({
    required this.accuracy,
    required this.color,
    required this.empty,
    super.key,
  });

  final Accuracy? accuracy;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) {
    final count = switch (accuracy) {
      null => 0,
      Accuracy.low => 1,
      Accuracy.medium => 2,
      Accuracy.high => 3,
    };
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 4,
              height: 4.0 + 5 * i,
              decoration: BoxDecoration(
                borderRadius: Corners.bar,
                color: i <= count ? color : empty.withValues(alpha: 0.25),
              ),
            ),
        ],
      ),
    );
  }
}
