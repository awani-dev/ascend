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
import 'package:ascend/features/sharing/presentation/file_buttons.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What stands on an image: Arabic, words in another language or both, and
/// always the source. Under Arabic there is room for its sound in Latin letters
/// too. The words name a source of their own if it is another one.
typedef ImageText = ({
  String? arabic,
  String? latin,
  String? words,
  String source,
  String? wordsSource,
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

class _ImageSheet extends ConsumerStatefulWidget {
  const new(this.text, {required this.isQuran, required this.basmala});
  final ImageText text;

  /// Written in a font of the Quran, not in one of the athkar.
  final bool isQuran;

  /// The one before the first verse of a surah.
  final String? basmala;

  @override
  ConsumerState<_ImageSheet> createState() => _ImageSheetState();
}

class _ImageSheetState extends ConsumerState<_ImageSheet> {
  final _picture = GlobalKey();
  var _shape = PictureShape.square;
  var _align = TextAlign.center;

  /// As in the app, until it is changed for this image. Words without Arabic
  /// are the text itself.
  late bool _withLatin = ref.showsTransliteration(context);
  late bool _withWords =
      widget.text.arabic == null || ref.showsTranslation(context);

  /// In percent of the largest size that fits.
  double _size = 100;

  late final _settings = ref.read(settingsProvider);
  late int _paper = _settings.appearance.seedColor;

  /// Black or white, whichever can be read, until a colour is picked.
  int _ink = AppearanceSettings.monochromeSeed;

  late AppFont _arabicFont = widget.isQuran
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
              (!widget.isQuran || font.forTranslation == font))
            font,
      ];
    }
    return language == 'ar' ? _arabicFonts(words) : [InterfaceFont.system];
  }();

  static List<AppFont> _arabicFonts(String text) => [
    for (final font in ArabicFont.values)
      if (font.forText(text) == font) font,
  ];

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
    final (:arabic, :latin, :words, :source, :wordsSource, :reference) =
        widget.text;
    final paper = Color(_paper);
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
      (widget.text.words != null || widget.text.latin != null);

  List<Widget> _controls(BuildContext context) {
    final l10n = context.l10n;
    final ImageText(:arabic, :latin, :words) = widget.text;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        child: Row(
          spacing: Space.md,
          children: [
            _Segments(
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
            _Segments(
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
      _Tool(
        icon: Icons.format_color_fill_outlined,
        label: l10n.background,
        child: _colors(_paper, (seed) => _paper = seed, isExact: true),
      ),
      _Tool(
        icon: Icons.format_color_text_outlined,
        label: l10n.textColor,
        child: _colors(_ink, (seed) => _ink = seed),
      ),
      if (arabic != null)
        _Tool(
          icon: Icons.font_download_outlined,
          label: l10n.arabicFont,
          child: _fonts(
            widget.isQuran ? QuranFont.values : _arabicFonts(arabic),
            chosen: _arabicFont,
            onChosen: (font) => _arabicFont = font,
          ),
        ),
      if (_hasChoice)
        _Tool(
          icon: Icons.translate_outlined,
          label: l10n.translation,
          child: _Strip(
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
            ],
          ),
        ),
      if ((words ?? latin) != null && _wordsFonts.length > 1)
        _Tool(
          icon: Icons.font_download_outlined,
          label: l10n.font,
          child: _fonts(
            _wordsFonts,
            chosen: _wordsFont,
            onChosen: (font) => _pickedWordsFont = font,
          ),
        ),
      _Tool(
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
    int seed,
    void Function(int seed) set, {
    bool isExact = false,
  }) => AccentPicker(
    appearance: _settings.appearance.copyWith(seedColor: seed),
    shown: seed,
    isExact: isExact,
    layout: (dots, chosen) => _Strip(chosen: chosen, children: dots),
    onPicked: (picked) => setState(() => set(picked)),
  );

  /// Each font in its own letters.
  Widget _fonts(
    List<AppFont> fonts, {
    required AppFont chosen,
    required ValueChanged<AppFont> onChosen,
  }) => _Strip(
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

/// One line of the controls. The icon says what it changes.
class _Tool extends StatelessWidget {
  const new({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: Space.xl),
      Tooltip(
        message: label,
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(width: Space.sm),
      Expanded(child: child),
    ],
  );
}

/// A few choices that an icon can show, on half of the line.
class _Segments<T> extends StatelessWidget {
  const new(
    this.choices, {
    required this.chosen,
    required this.onChosen,
    this.direction,
  });

  final Map<T, (IconData, String)> choices;
  final T chosen;
  final ValueChanged<T> onChosen;
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Directionality(
      textDirection: direction ?? Directionality.of(context),
      child: SegmentedButton(
        showSelectedIcon: false,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        segments: [
          for (final MapEntry(key: value, value: (icon, name))
              in choices.entries)
            ButtonSegment(value: value, tooltip: name, icon: Icon(icon)),
        ],
        selected: {chosen},
        onSelectionChanged: (all) => onChosen(all.single),
      ),
    ),
  );
}

/// Choices on one line that goes on beyond the edge. It opens where the chosen
/// one can be seen.
class _Strip extends StatefulWidget {
  const new({required this.chosen, required this.children, this.spacing = 0});

  final int chosen;
  final double spacing;
  final List<Widget> children;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _first = GlobalKey();
  late final int _opensAt = widget.chosen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chosen = _first.currentContext;
      if (chosen == null) return;
      // Only this line: the controls must not scroll with it.
      Scrollable.of(chosen).position
          .ensureVisible(chosen.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: .horizontal,
    padding: const EdgeInsetsDirectional.only(end: Space.xl),
    child: Row(
      spacing: widget.spacing,
      children: [
        for (final (i, child) in widget.children.indexed)
          KeyedSubtree(key: i == _opensAt ? _first : ValueKey(i), child: child),
      ],
    ),
  );
}
