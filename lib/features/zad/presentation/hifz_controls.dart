import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What to do now, over the buttons for it.
class _Panel extends StatelessWidget {
  const new({required this.hint, required this.children, required super.key});

  final String hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FadeSwitcher(
    alignment: Alignment.bottomCenter,
    child: Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        ...children,
      ],
    ),
  );
}

/// For a verse that is learned for the first time.
class LearnControls extends StatelessWidget {
  const new({
    required this.stage,
    required this.isCovered,
    required this.onShow,
    required this.onAgain,
    required this.onNext,
    super.key,
  });

  final LearnStage stage;
  final bool isCovered;
  final VoidCallback onShow;
  final VoidCallback onAgain;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = switch (stage) {
      LearnStage.read => l10n.learnRead,
      LearnStage.everyOther => l10n.learnEveryOther,
      LearnStage.firstWord => l10n.learnFirstWord,
      LearnStage.memory => l10n.learnMemory,
      LearnStage.joined => l10n.learnJoined,
    };
    return _Panel(
      key: ValueKey(stage),
      hint: hint,
      children: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
          onPressed: isCovered ? onShow : onNext,
          child: Text(isCovered ? l10n.showVerse : l10n.nextStep),
        ),
        if (stage == LearnStage.read)
          // Nothing to skip, but the button above stays where it is.
          const SizedBox(height: 48)
        else
          TextButton(
            style: TextButton.styleFrom(minimumSize: ButtonSize.other),
            onPressed: isCovered ? onNext : onAgain,
            child: Text(isCovered ? l10n.skip : l10n.again),
          ),
      ],
    );
  }
}

/// For a verse that comes back.
class ReviewControls extends StatelessWidget {
  const new({
    required this.isCovered,
    required this.hasHelped,
    required this.hasUnderlined,
    required this.daysAfter,
    required this.onShow,
    required this.onNextWord,
    required this.onAnswer,
    super.key,
  });

  final bool isCovered;

  /// Whether words were uncovered one by one.
  final bool hasHelped;
  final bool hasUnderlined;
  final int Function(Recall) daysAfter;
  final VoidCallback onShow;
  final VoidCallback? onNextWord;
  final ValueChanged<Recall> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isCovered) {
      return _Panel(
        key: const ValueKey('covered'),
        hint: l10n.sayThenUncover,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
            onPressed: onShow,
            child: Text(l10n.showVerse),
          ),
          if (onNextWord case final onNextWord?)
            FilledButton.tonal(
              style: FilledButton.styleFrom(minimumSize: ButtonSize.other),
              onPressed: onNextWord,
              child: Text(l10n.showNextWord),
            ),
        ],
      );
    }
    final answers = [
      for (final (recall, label) in [
        (Recall.helped, l10n.neededHelp),
        (Recall.hesitated, l10n.hesitated),
        (Recall.known, l10n.knewIt),
      ])
        _RecallButton(
          label: label,
          days: daysAfter(recall),
          // A suggestion, which the user can overrule.
          isSuggested: hasHelped && recall == Recall.helped,
          onPressed: () => onAnswer(recall),
        ),
    ];
    final isLarge = context.hasLargeText;
    return _Panel(
      key: const ValueKey('open'),
      hint: l10n.howDidItGo,
      children: [
        if (isLarge)
          ...answers
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [for (final answer in answers) Expanded(child: answer)],
            ),
          ),
        if (hasUnderlined)
          Text(
            l10n.helpedBefore,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

class _RecallButton extends ConsumerWidget {
  const new({
    required this.label,
    required this.days,
    required this.isSuggested,
    required this.onPressed,
  });

  final String label;
  final int days;
  final bool isSuggested;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = FilledButton.styleFrom(
      minimumSize: const Size(48, 72),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      shape: const RoundedRectangleBorder(borderRadius: Corners.inner),
    );
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text(
          ref
              .formatter(context)
              .digits(
                days <= 1 ? l10n.comesBackTomorrow : l10n.comesBackIn(days),
              ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
        ),
      ],
    );
    return isSuggested
        ? FilledButton(style: style, onPressed: onPressed, child: child)
        : FilledButton.tonal(style: style, onPressed: onPressed, child: child);
  }
}
