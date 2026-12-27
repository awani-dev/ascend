import 'dart:async';
import 'dart:ui' as ui;

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_picker.dart';
import 'package:ascend/features/sharing/presentation/file_buttons.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What stands on an image: Arabic, words in another language or both, and
/// always the source.
typedef ImageText = ({
  String? arabic,
  String? words,
  String source,
  HadithReference? reference,
});

/// Opens the sheet that makes an image of [text].
class ImageButton extends StatelessWidget {
  const new(this.text, {super.key});
  final ImageText text;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.asImage,
    onPressed: () => unawaited(showImageSheet(context, text)),
    icon: const Icon(Icons.image_outlined),
  );
}

Future<void> showImageSheet(
  BuildContext context,
  ImageText text, {
  bool isQuran = false,
  String? basmala,
}) => showSheet(
  context,
  (_) => _ImageSheet(text, isQuran: isQuran, basmala: basmala),
);

enum _Look { light, dark, colored }

class _ImageSheet extends ConsumerStatefulWidget {
  const new(this.text, {required this.isQuran, required this.basmala});
  final ImageText text;

  /// Written in the font of the Quran, not in that of the athkar.
  final bool isQuran;

  /// The one before the first verse of a surah.
  final String? basmala;

  @override
  ConsumerState<_ImageSheet> createState() => _ImageSheetState();
}

class _ImageSheetState extends ConsumerState<_ImageSheet> {
  final _picture = GlobalKey();
  var _shape = PictureShape.square;
  var _look = _Look.colored;
  var _withWords = true;
  var _align = TextAlign.center;

  /// In percent of the largest size that fits.
  double _size = 100;
  late int _seed = ref.read(settingsProvider).appearance.seedColor;

  /// Black or white, whichever can be read, until a colour is picked.
  int _textSeed = AppearanceSettings.monochromeSeed;

  /// Whether the controls of the text are open, not those of the image.
  bool _isText = false;

  Future<NewFile> _draw() async {
    final boundary =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: PictureShape.sharpness);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return (
      name: 'ascend.png',
      type: 'image/png',
      bytes: Uint8List.sublistView(data!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:arabic, :words, :source, :reference) = widget.text;
    final colors = AscendTheme.accent(_seed, _look == .dark ? .dark : .light);
    final (paper, ink) = _look == .colored
        ? (colors.primary, colors.onPrimary)
        : (colors.surface, colors.onSurface);
    // The shade of the colour that can be read on this ground.
    final textColor = _textSeed == AppearanceSettings.monochromeSeed
        ? ink
        : AscendTheme.accent(
            _textSeed,
            _look == .light ? .light : .dark,
          ).primary;
    const size = 36.0;
    return SheetBody(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: Space.md,
        children: [
          SectionHeading(l10n.asImage),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.28,
            child: FittedBox(
              child: DecoratedBox(
                position: .foreground,
                // Sets a light image off from a light page.
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: RepaintBoundary(
                  key: _picture,
                  child: TextPicture(
                    shape: _shape,
                    paper: paper,
                    ink: ink,
                    textColor: textColor,
                    align: _align,
                    size: _size / 100,
                    basmala: widget.basmala,
                    arabic: arabic,
                    arabicStyle: widget.isQuran
                        ? ref.quranStyle(size, height: 1.9)
                        : ref.arabicStyle(arabic ?? '', size, height: 1.9),
                    words: _withWords || arabic == null ? words : null,
                    source: ref.formatter(context).digits(source),
                    proof: reference == null
                        ? null
                        : '${gradeText(context, reference)}\n${reference.link}',
                  ),
                ),
              ),
            ),
          ),
          SegmentedButton(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(l10n.imageTab)),
              ButtonSegment(value: true, label: Text(l10n.textTab)),
            ],
            selected: {_isText},
            onSelectionChanged: (chosen) =>
                setState(() => _isText = chosen.single),
          ),
          // As tall as the taller one, so that nothing jumps.
          IndexedStack(
            index: _isText ? 1 : 0,
            children: [_imageControls(), _textControls()],
          ),
          FileButtons(make: _draw),
        ],
      ),
    );
  }

  Widget _imageControls() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: Space.md,
      children: [
        ChoiceChips(
          {
            PictureShape.square: l10n.imageSquare,
            PictureShape.portrait: l10n.imagePortrait,
            PictureShape.story: l10n.imageStory,
          },
          chosen: _shape,
          onChosen: (shape) => setState(() => _shape = shape),
        ),
        ChoiceChips(
          {
            _Look.colored: l10n.imageColored,
            _Look.light: l10n.themeLight,
            _Look.dark: l10n.themeDark,
          },
          chosen: _look,
          onChosen: (look) => setState(() => _look = look),
        ),
        // Light and dark pages of all colours look nearly the same.
        if (_look == .colored) _colors(_seed, (seed) => _seed = seed),
      ],
    );
  }

  Widget _textControls() {
    final l10n = context.l10n;
    final (:arabic, :words, source: _, reference: _) = widget.text;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: Space.md,
      children: [
        _colors(_textSeed, (seed) => _textSeed = seed),
        // Left stays on the left in Arabic too.
        Directionality(
          textDirection: .ltr,
          child: SegmentedButton(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: TextAlign.left,
                tooltip: l10n.alignLeft,
                icon: const Icon(Icons.format_align_left_outlined),
              ),
              ButtonSegment(
                value: TextAlign.center,
                tooltip: l10n.alignCenter,
                icon: const Icon(Icons.format_align_center_outlined),
              ),
              ButtonSegment(
                value: TextAlign.right,
                tooltip: l10n.alignRight,
                icon: const Icon(Icons.format_align_right_outlined),
              ),
            ],
            selected: {_align},
            onSelectionChanged: (chosen) =>
                setState(() => _align = chosen.single),
          ),
        ),
        SliderTile(
          label: l10n.textSize,
          value: _size,
          format: (size) => ref.formatter(context).percent(size / 100),
          min: 40,
          max: 100,
          step: 10,
          defaultValue: 100,
          onChanged: (size) => setState(() => _size = size),
        ),
        if (arabic != null && words != null)
          SettingSwitch(
            title: l10n.withTranslation,
            value: _withWords,
            onChanged: (on) => setState(() => _withWords = on),
          ),
      ],
    );
  }

  Widget _colors(int seed, void Function(int seed) set) => AccentPicker(
    appearance: ref
        .watch(settingsProvider.select((s) => s.appearance))
        .copyWith(seedColor: seed),
    shown: seed,
    onPicked: (picked) => setState(() => set(picked)),
  );
}
