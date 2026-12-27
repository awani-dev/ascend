import 'dart:async';
import 'dart:ui' as ui;

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/accent_picker.dart';
import 'package:ascend/features/sharing/presentation/backdrop.dart';
import 'package:ascend/features/sharing/presentation/file_buttons.dart';
import 'package:ascend/features/sharing/presentation/image_controls.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What stands on an image: Arabic, words in another language or both, and
/// always the source. Under Arabic there is room for its sound in Latin letters
/// too, and for the reward that the hadith promises. The words name a source of
/// their own if it is another one.
typedef ImageText = ({
  String? arabic,
  String? latin,
  String? words,
  String source,
  String? wordsSource,
  String? reward,
  HadithReference? reference,
});

/// Opens the sheet that makes an image of [text].
class ImageButton extends StatelessWidget {
  const new(this.text, {required this.place, super.key});
  final ImageText text;
  final TextPlace place;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.asImage,
    onPressed: () => unawaited(showImageSheet(context, text, place: place)),
    icon: const Icon(Icons.image_outlined),
  );
}

Future<void> showImageSheet(
  BuildContext context,
  ImageText text, {
  required TextPlace place,
  String? basmala,
}) => showSheet(
  context,
  (_) => _ImageSheet(text, place: place, basmala: basmala),
);

class _ImageSheet extends ConsumerStatefulWidget {
  const new(this.text, {required this.place, required this.basmala});
  final ImageText text;

  /// Where the text is from. The Quran has fonts of its own.
  final TextPlace place;

  /// The one before the first verse of a surah.
  final String? basmala;

  @override
  ConsumerState<_ImageSheet> createState() => _ImageSheetState();
}

class _ImageSheetState extends ConsumerState<_ImageSheet> {
  final _picture = GlobalKey();
  var _shape = PictureShape.square;
  var _align = TextAlign.center;

  /// As at its place, until it is changed for this image. Words without Arabic
  /// are the text itself.
  late bool _withLatin = _shows(Words.transliteration);
  late bool _withWords =
      widget.text.arabic == null || _shows(Words.translation);
  late bool _withReward = _shows(Words.reward);

  bool _shows(Words words) => ref.shows(context, words, widget.place);

  /// In percent of the largest size that fits.
  double _size = 100;

  late final _settings = ref.read(settingsProvider);
  late int _paper = _settings.appearance.seedColor;

  /// Stands in for the colour until one is picked again.
  Backdrop? _backdrop;
  bool _pictureFailed = false;

  /// Black or white, whichever can be read, until a colour is picked.
  int _ink = AppearanceSettings.monochromeSeed;

  bool get _isQuran => widget.place == TextPlace.quran;

  late AppFont _arabicFont = _isQuran
      ? _settings.quran.font
      : _settings.appearance.arabicFont.forText(widget.text.arabic ?? '');

  /// Until one is picked, that of the app if it has the letters.
  AppFont? _pickedWordsFont;

  AppFont get _wordsFont {
    final app = _settings.appearance.interfaceFont;
    return _pickedWordsFont ??
        (_wordsFonts.contains(app) ? app : _wordsFonts.first);
  }

  /// Those with the letters of the words, which are English under Arabic, or
  /// else in the language of the app. The phone has a font for the languages
  /// that ours lack.
  late final List<AppFont> _wordsFonts = () {
    final words = widget.text.words ?? '';
    final language = widget.text.arabic == null ? context.languageCode : 'en';
    if (RegExp('[a-zA-Z]').hasMatch(words)) {
      return [
        for (final font in InterfaceFont.values)
          if (font.forLanguage(language) == font &&
              (!_isQuran || font.forTranslation == font))
            font,
      ];
    }
    return language == 'ar' ? _arabicFonts(words) : [InterfaceFont.system];
  }();

  static List<AppFont> _arabicFonts(String text) => [
    for (final font in ArabicFont.values)
      if (font.forText(text) == font) font,
  ];

  /// The words are Arabic only in the Arabic app.
  TextStyle _rewardStyle(String reward) => switch (_arabicFont) {
    final ArabicFont font when context.languageCode == 'ar' => fontStyle(
      font.forText(reward),
      20,
      height: 1.7,
    ),
    _ => fontStyle(_wordsFont, 14, height: 1.5),
  };

  @override
  void dispose() {
    _backdrop?.image.dispose();
    super.dispose();
  }

  void _setBackdrop(Backdrop? backdrop) {
    _backdrop?.image.dispose();
    _backdrop = backdrop;
    _pictureFailed = false;
  }

  Future<void> _pickBackdrop() async {
    final services = ref.read(servicesProvider);
    Backdrop? picked;
    try {
      final file = await services.files.pickPicture();
      if (file == null) return;
      picked = await readBackdrop(file);
    } on Exception catch (error, stack) {
      services.log.add(error, stack);
    }
    if (!mounted) {
      picked?.image.dispose();
      return;
    }
    setState(
      () => picked == null ? _pictureFailed = true : _setBackdrop(picked),
    );
  }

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
    final (
      :arabic,
      :latin,
      :words,
      :source,
      :wordsSource,
      :reward,
      :reference,
    ) = widget.text;
    final paper = _backdrop?.paper ?? Color(_paper);
    final ink = AscendTheme.inkOn(paper);
    // What the controls below leave, so that all of it fits on most phones.
    final room =
        MediaQuery.sizeOf(context).height -
        (words == null ? 450 : 500) -
        (_hasChoice ? 50 : 0);
    return SafeArea(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          SizedBox(
            height: room.clamp(160, 420),
            child: FittedBox(
              child: DecoratedBox(
                position: .foreground,
                // Sets an image off from a page of the same colour.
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
                    backdrop: _backdrop,
                    ink: ink,
                    textColor: _ink == AppearanceSettings.monochromeSeed
                        ? ink
                        : AscendTheme.readable(Color(_ink), paper),
                    align: _align,
                    size: _size / 100,
                    basmala: widget.basmala,
                    arabic: arabic,
                    arabicStyle: fontStyle(_arabicFont, 36, height: 1.9),
                    latin: _withLatin ? latin : null,
                    words: _withWords ? words : null,
                    wordsStyle: fontStyle(_wordsFont, 17, height: 1.5),
                    reward: _withReward ? reward : null,
                    rewardStyle: _rewardStyle(reward ?? ''),
                    source: ref.formatter(context).digits(source),
                    proof: reference == null
                        ? (_withWords ? wordsSource : null)
                        : '${gradeText(context, reference)}\n${reference.link}',
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Column(
                crossAxisAlignment: .stretch,
                children: _controls(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Whether anything can be left out: there are words under Arabic.
  bool get _hasChoice =>
      widget.text.arabic != null &&
      (widget.text.words ?? widget.text.latin ?? widget.text.reward) != null;

  List<Widget> _controls(BuildContext context) {
    final l10n = context.l10n;
    final ImageText(:arabic, :latin, :words, :reward) = widget.text;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        child: Row(
          spacing: Space.md,
          children: [
            ImageSegments(
              {
                PictureShape.square: (
                  Icons.crop_square_outlined,
                  l10n.imageSquare,
                ),
                PictureShape.portrait: (
                  Icons.crop_portrait_outlined,
                  l10n.imagePortrait,
                ),
                PictureShape.story: (
                  Icons.stay_current_portrait_outlined,
                  l10n.imageStory,
                ),
              },
              chosen: _shape,
              onChosen: (shape) => setState(() => _shape = shape),
            ),
            // Left stays on the left in Arabic too.
            ImageSegments(
              {
                TextAlign.left: (
                  Icons.format_align_left_outlined,
                  l10n.alignLeft,
                ),
                TextAlign.center: (
                  Icons.format_align_center_outlined,
                  l10n.alignCenter,
                ),
                TextAlign.right: (
                  Icons.format_align_right_outlined,
                  l10n.alignRight,
                ),
              },
              chosen: _align,
              onChosen: (align) => setState(() => _align = align),
              direction: .ltr,
            ),
          ],
        ),
      ),
      const SizedBox(height: Space.sm),
      ImageTool(
        icon: Icons.format_color_fill_outlined,
        label: l10n.background,
        child: Row(
          children: [
            // It does not scroll with the colours, or it would not be seen.
            BackdropDot(
              backdrop: _backdrop,
              onTap: () => unawaited(_pickBackdrop()),
            ),
            Expanded(
              child: _colors(_backdrop == null ? _paper : null, (seed) {
                _paper = seed;
                _setBackdrop(null);
              }, isExact: true),
            ),
          ],
        ),
      ),
      if (_pictureFailed)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.xl),
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.pictureFailed,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
      ImageTool(
        icon: Icons.format_color_text_outlined,
        label: l10n.textColor,
        child: _colors(_ink, (seed) => _ink = seed),
      ),
      if (arabic != null)
        ImageTool(
          icon: Icons.font_download_outlined,
          label: l10n.arabicFont,
          child: _fonts(
            _isQuran ? QuranFont.values : _arabicFonts(arabic),
            chosen: _arabicFont,
            onChosen: (font) => _arabicFont = font,
          ),
        ),
      if (_hasChoice)
        ImageTool(
          icon: Icons.translate_outlined,
          label: l10n.translation,
          child: ImageStrip(
            chosen: 0,
            spacing: Space.sm,
            children: [
              if (latin != null)
                FilterChip(
                  label: Text(l10n.transliteration),
                  selected: _withLatin,
                  onSelected: (on) => setState(() => _withLatin = on),
                ),
              if (words != null)
                FilterChip(
                  label: Text(l10n.translation),
                  selected: _withWords,
                  onSelected: (on) => setState(() => _withWords = on),
                ),
              if (reward != null)
                FilterChip(
                  label: Text(l10n.reward),
                  selected: _withReward,
                  onSelected: (on) => setState(() => _withReward = on),
                ),
            ],
          ),
        ),
      if ((words ?? latin) != null && _wordsFonts.length > 1)
        ImageTool(
          icon: Icons.font_download_outlined,
          label: l10n.font,
          child: _fonts(
            _wordsFonts,
            chosen: _wordsFont,
            onChosen: (font) => _pickedWordsFont = font,
          ),
        ),
      ImageTool(
        icon: Icons.format_size_outlined,
        label: l10n.textSize,
        child: Slider(
          min: 40,
          max: 100,
          divisions: 6,
          value: _size,
          label: ref.formatter(context).percent(_size / 100),
          semanticFormatterCallback: (size) =>
              ref.formatter(context).percent(size / 100),
          onChanged: (size) => setState(() => _size = size),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.xl,
          Space.sm,
          Space.xl,
          Space.sm,
        ),
        child: FileButtons(make: _draw),
      ),
    ];
  }

  Widget _colors(
    int? seed,
    void Function(int seed) set, {
    bool isExact = false,
  }) => AccentPicker(
    appearance: _settings.appearance.copyWith(seedColor: seed),
    shown: seed,
    isExact: isExact,
    layout: (dots, chosen) => ImageStrip(chosen: chosen, children: dots),
    onPicked: (picked) => setState(() => set(picked)),
  );

  /// Each font in its own letters.
  Widget _fonts(
    List<AppFont> fonts, {
    required AppFont chosen,
    required ValueChanged<AppFont> onChosen,
  }) => ImageStrip(
    chosen: fonts.indexOf(chosen),
    spacing: Space.sm,
    children: [
      for (final font in fonts)
        ChoiceChip(
          showCheckmark: false,
          label: switch (font) {
            InterfaceFont(:final family, :final label) => Text(
              label ?? context.l10n.phoneFont,
              style: TextStyle(fontFamily: family),
            ),
            _ => Text(
              'أبجد',
              semanticsLabel: font.label,
              style: fontStyle(font, 18),
              // Some fonts leave much more room above the letters than others.
              strutStyle: const StrutStyle(
                fontSize: 18,
                height: 1.3,
                forceStrutHeight: true,
              ),
            ),
          },
          selected: font == chosen,
          onSelected: (_) => setState(() => onChosen(font)),
        ),
    ],
  );
}
