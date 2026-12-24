import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The number to tap. It swells a little with each count.
class CountButton extends StatefulWidget {
  const new({
    required this.label,
    required this.count,
    required this.target,
    required this.isDone,
    required this.onTap,
    this.isSmall = false,
    super.key,
  });

  final String label;
  final String count;
  final String? target;

  /// Whether the round is complete.
  final bool isDone;

  /// A pill among other things, in place of a wide area.
  final bool isSmall;
  final VoidCallback onTap;

  @override
  State<CountButton> createState() => _CountButtonState();
}

class _CountButtonState extends State<CountButton>
    with SingleTickerProviderStateMixin {
  late final _swell = AnimationController(vsync: this, value: 1);

  @override
  void didUpdateWidget(CountButton old) {
    super.didUpdateWidget(old);
    if (old.count == widget.count) return;
    final duration = Motion.of(context, Motion.short);
    if (duration == Duration.zero) return;
    _swell
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _swell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final CountButton(:count, :target, :isSmall, :isDone) = widget;
    final ink = isSmall
        ? (isDone ? colors.onPrimary : colors.onPrimaryContainer)
        : (isDone ? colors.primary : colors.onSurface);
    return Semantics(
      button: true,
      label: widget.label,
      value: [count, ?target].join(' '),
      excludeSemantics: true,
      onTap: widget.onTap,
      child: Material(
        color: !isSmall
            ? Colors.transparent
            : isDone
            ? colors.primary
            : colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('tasbeeh-tap'),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isSmall ? 52 : 60,
              minWidth: 88,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ScaleTransition(
                  scale: _swell.drive(
                    TweenSequence([
                      TweenSequenceItem(
                        tween: Tween(begin: 1, end: 1.12),
                        weight: 1,
                      ),
                      TweenSequenceItem(
                        tween: Tween(begin: 1.12, end: 1),
                        weight: 2,
                      ),
                    ]),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      // The number comes before its target in every language.
                      textDirection: TextDirection.ltr,
                      children: [
                        Text(
                          count,
                          style: TextStyle(
                            fontSize: isSmall ? 24 : 44,
                            height: 1.2,
                            color: ink,
                            fontFeatures: tabularFigures,
                          ),
                        ),
                        if (target != null) ...[
                          SizedBox(width: isSmall ? 4 : 8),
                          Text(
                            target,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: isSmall ? 14 : 20,
                              color: isSmall ? ink : colors.onSurfaceVariant,
                              fontFeatures: tabularFigures,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A line with one part for each phrase of the round.
class CountBar extends ConsumerWidget {
  const new(this.phraseFractions, {super.key});

  /// How far each part is, from 0 to 1.
  final List<double> phraseFractions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final height = 8 * ref.progressThickness;
    return ExcludeSemantics(
      child: Row(
        spacing: 5,
        children: [
          for (final fraction in phraseFractions)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(height / 2),
                child: Container(
                  height: height,
                  color: colors.surfaceContainerHighest,
                  alignment: AlignmentDirectional.centerStart,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: fraction),
                    duration: Motion.of(context, Motion.medium),
                    curve: Motion.curve,
                    builder: (_, value, _) => FractionallySizedBox(
                      widthFactor: value,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(height / 2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
