import 'dart:async';
import 'dart:math';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/haptic_player.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/covered_ayahs.dart';
import 'package:ascend/features/zad/presentation/hifz_controls.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_session_end.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Takes the user through what is due today, and then through what is new.
/// Every answer is stored at once, so that nothing is lost by leaving.
class HifzSessionScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HifzSessionScreen> createState() => _HifzSessionScreenState();
}

class _HifzSessionScreenState extends ConsumerState<HifzSessionScreen> {
  late final DevicePlatform _device = ref.read(servicesProvider).device;
  late final AppLifecycleListener _lifecycle;

  /// The verses of this session, once they are known.
  List<AyahRef>? _verses;
  int _index = 0;

  /// Whether the verse on screen is learned for the first time, and joined to
  /// the one before it. Kept, because the answer changes both.
  bool _isNew = false;
  bool _joins = false;
  int _step = 0;

  /// Words that were uncovered one by one.
  final Set<int> _shown = {};
  bool _isOpen = false;
  bool _isSaving = false;

  int _reviewed = 0;
  int _learned = 0;
  Set<int> _firmBefore = const {};
  bool _isDone = false;

  /// When the verse on screen appeared, or the app came back.
  DateTime? _since;
  Duration _spent = Duration.zero;

  DateTime get _now => ref.read(servicesProvider).clock.nowUtc();

  @override
  void initState() {
    super.initState();
    if (ref.read(settingsProvider).quran.keepAwake) {
      unawaited(_device.keepScreenOn(enabled: true));
    }
    _lifecycle = AppLifecycleListener(onHide: _stopClock, onShow: _startClock);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_device.keepScreenOn(enabled: false));
    super.dispose();
  }

  void _startClock() => _since ??= _now;

  void _stopClock() {
    if (_since case final since?) _spent += _now.difference(since);
    _since = null;
  }

  Set<int> _firmSurahs(Hifz hifz) {
    final surahs = ref.read(surahsProvider).value ?? const [];
    final ladder = ref.read(settingsProvider).zad.ladder;
    final day = ref.read(zadDayProvider);
    return {
      for (final number in hifz.bySurah.keys)
        if (number <= surahs.length &&
            hifz.memoryOf(surahs[number - 1], ladder, day) == SurahMemory.firm)
          number,
    };
  }

  /// Shows the verse at [index], covered.
  void _open(int index, Hifz hifz) {
    final at = _verses![index];
    _index = index;
    _isNew = hifz.byRef[at]?.memory == null;
    _joins =
        _isNew &&
        hifz.byRef[(surah: at.surah, ayah: at.ayah - 1)]?.memory != null;
    _step = 0;
    _cover();
    _spent = Duration.zero;
    _since = _now;
  }

  void _cover() {
    _shown.clear();
    _isOpen = false;
  }

  void _goToStep(int step) => setState(() {
    _step = step;
    _cover();
  });

  void _showNextWord(Set<int> covered) {
    if (covered.isEmpty) return;
    ref.read(hapticsProvider).play(HapticCue.count);
    setState(() {
      _shown.add(covered.reduce(min));
      _isOpen = covered.length == 1;
    });
  }

  Future<void> _answer(Recall recall) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      _stopClock();
      final hifz = ref.read(hifzProvider.notifier);
      await hifz.answer(
        _verses![_index],
        recall,
        seconds: _spent.inSeconds,
        // Whoever knew it only looked at the words to check.
        slipped: recall == Recall.known || _isNew ? const [] : _shown,
      );
      _isNew ? _learned++ : _reviewed++;
      if (_index + 1 == _verses!.length && mounted) {
        // There may be more, if this took less time than expected.
        final day = await ref.read(hifzDayProvider.future);
        if (!mounted) return;
        if (day.today.isDone) {
          await hifz.finishDay();
          if (!mounted) return;
          ref.read(hapticsProvider).play(HapticCue.complete);
          setState(() => _isDone = true);
          return;
        }
        _verses!.addAll([...day.today.review, ...day.today.learn]);
      }
      if (!mounted) return;
      ref.read(hapticsProvider).play(HapticCue.milestone);
      final now = ref.read(hifzProvider).requireValue;
      setState(() => _open(_index + 1, now));
    } finally {
      _isSaving = false;
      if (mounted && !_isDone) _startClock();
    }
  }

  void _close() =>
      context.canPop() ? context.pop() : GoRouter.of(context).go('/quran');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (appearance, page) = ref.watch(
      settingsProvider.select((s) => (s.appearance, s.quran.page)),
    );
    final loaded = ref.watch(hifzDayProvider);
    final surahs = ref.watch(surahsProvider);
    final hifz = ref.watch(hifzProvider).value;
    final messenger = ScaffoldMessenger.of(context);
    if (_verses == null &&
        loaded.hasValue &&
        !loaded.isLoading &&
        surahs.hasValue &&
        hifz != null) {
      final HifzDay(:today) = loaded.requireValue;
      _verses = [...today.review, ...today.learn];
      _firmBefore = _firmSurahs(hifz);
      _isDone = _verses!.isEmpty;
      if (!_isDone) _open(0, hifz);
    }
    return Theme(
      data: AscendTheme.page(Theme.of(context), appearance, page),
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && !_isDone && _reviewed + _learned > 0) {
            messenger.showSnackBar(SnackBar(content: Text(l10n.answersSaved)));
          }
        },
        child: PageFrame(
          hasOwnBar: true,
          body: SafeArea(
            child: _verses == null
                ? Unread(
                    hasFailed: loaded.hasError || surahs.hasError,
                    skeleton: const Skeleton.text(),
                    onRetry: () => ref
                      ..invalidate(surahsProvider)
                      ..invalidate(letterCountsProvider)
                      ..invalidate(hifzProvider),
                  )
                : ReadableWidth(
                    child: _isDone
                        ? HifzSessionEnd(
                            surahs: surahs.requireValue,
                            reviewed: _reviewed,
                            learned: _learned,
                            firm: _firmSurahs(hifz!).difference(_firmBefore),
                            onClose: _close,
                          )
                        : _verse(context, surahs.requireValue),
                  ),
          ),
        ),
      ),
    );
  }

  /// The verse at hand, with the buttons that belong to it.
  Widget _verse(BuildContext context, List<Surah> surahs) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final verses = _verses!;
    final at = verses[_index];
    final loaded = ref.watch(ayahProvider(at));
    final before = _joins
        ? ref.watch(ayahProvider((surah: at.surah, ayah: at.ayah - 1))).value
        : null;
    // The next one is ready when it is needed.
    if (_index + 1 < verses.length) {
      ref.watch(ayahProvider(verses[_index + 1]));
    }
    final ayah = loaded.value;
    final words = ayah == null ? 0 : wordsOf(ayah.layoutParts.body).length;
    final wordsBefore = before == null
        ? 0
        : wordsOf(before.layoutParts.body).length;
    final stages = LearnStage.of(words, joins: before != null);
    final stage = _isNew ? stages[min(_step, stages.length - 1)] : null;
    final isJoined = stage == LearnStage.joined;
    final covered = _isOpen
        ? const <int>{}
        : (stage ?? LearnStage.memory)
              .covers(isJoined ? wordsBefore + words : words)
              .difference(_shown);
    final slips = ref.watch(hifzProvider).value?.byRef[at]?.slips ?? const {};
    // Once can happen. Only what goes wrong again needs a sign.
    final underlined = _isNew
        ? const <int>{}
        : {
            for (final MapEntry(key: word, value: times) in slips.entries)
              if (times > 1) word,
          };
    final part = _isNew ? _step / stages.length : 0;
    return Column(
      children: [
        _SessionBar(
          place: placeName(context, format, surahs, at),
          verse: format.digits(
            l10n.verseOf('${_index + 1}', '${verses.length}'),
          ),
          onClose: _close,
        ),
        _Progress((_index + part) / verses.length),
        Expanded(
          child: ayah == null
              ? Unread(
                  hasFailed: loaded.hasError,
                  skeleton: const Skeleton.text(),
                  onRetry: () => ref.invalidate(ayahProvider(at)),
                )
              : _VerseText(
                  // Another verse begins at its top.
                  key: ValueKey((at, isJoined)),
                  ayahs: [if (isJoined) before!, ayah],
                  covered: covered,
                  underlined: underlined,
                  onTap: () => _showNextWord(covered),
                ),
        ),
        if (ayah != null)
          ConstrainedBox(
            // Very large text must leave some room for the verse.
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.48,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: stage != null
                  ? LearnControls(
                      stage: stage,
                      isCovered: covered.isNotEmpty,
                      onShow: () => setState(() => _isOpen = true),
                      onAgain: () => _goToStep(_step),
                      onNext: _step + 1 < stages.length
                          ? () => _goToStep(_step + 1)
                          : () => unawaited(_answer(Recall.learned)),
                    )
                  : ReviewControls(
                      isCovered: covered.isNotEmpty,
                      hasHelped: _shown.isNotEmpty,
                      hasUnderlined: underlined.isNotEmpty,
                      daysAfter: _daysAfter(at),
                      onShow: () => setState(() => _isOpen = true),
                      onNextWord: words > 1
                          ? () => _showNextWord(covered)
                          : null,
                      onAnswer: (recall) => unawaited(_answer(recall)),
                    ),
            ),
          ),
      ],
    );
  }

  /// In how many days [at] comes back after each answer.
  int Function(Recall) _daysAfter(AyahRef at) {
    final day = ref.watch(zadDayProvider);
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final memory = ref.watch(hifzProvider).value?.byRef[at]?.memory;
    return (recall) =>
        ladder.after(memory, recall, day).due.differenceInDays(day);
  }
}

/// The way out, where the user is, and how the text looks.
class _SessionBar extends StatelessWidget {
  const new({required this.place, required this.verse, required this.onClose});

  final String place;

  /// Which one of today's verses it is.
  final String verse;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.close,
            onPressed: onClose,
            icon: const Icon(Icons.close_outlined),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  place,
                  textAlign: TextAlign.center,
                  style: titleStyle(theme.textTheme.titleLarge)
                      ?.copyWith(height: 1.2),
                ),
                Text(
                  verse,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.textAndPage,
            onPressed: () => unawaited(showTextAndPage(context)),
            icon: const Icon(Icons.format_size_outlined),
          ),
        ],
      ),
    );
  }
}

/// How much of the session is done, from 0 to 1.
class _Progress extends ConsumerWidget {
  const new(this.value);
  final double value;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: Motion.of(context, Motion.long),
        curve: Motion.curve,
        builder: (_, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 6 * ref.progressThickness,
          borderRadius: Corners.bar,
          backgroundColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
        ),
      ),
    ),
  );
}

/// The verse, in the middle of the page while it is short.
class _VerseText extends StatelessWidget {
  const new({
    required this.ayahs,
    required this.covered,
    required this.underlined,
    required this.onTap,
    super.key,
  });

  final List<Ayah> ayahs;
  final Set<int> covered;
  final Set<int> underlined;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(0, constraints.maxHeight - 24),
        ),
        child: Center(
          child: CoveredAyahs(
            ayahs: ayahs,
            covered: covered,
            underlined: underlined,
            onTap: onTap,
          ),
        ),
      ),
    ),
  );
}
