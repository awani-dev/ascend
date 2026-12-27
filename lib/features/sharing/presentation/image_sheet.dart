import 'dart:async';
import 'dart:ui' as ui;

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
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
}) => showSheet(context, (_) => _ImageSheet(text, isQuran: isQuran));

enum _Look { light, dark, colored }

class _ImageSheet extends ConsumerStatefulWidget {
  const new(this.text, {required this.isQuran});
  final ImageText text;

  /// Written in the font of the Quran, not in that of the athkar.
  final bool isQuran;

  @override
  ConsumerState<_ImageSheet> createState() => _ImageSheetState();
}

class _ImageSheetState extends ConsumerState<_ImageSheet> {
  final _picture = GlobalKey();
  var _shape = PictureShape.square;
  var _look = _Look.colored;
  var _withWords = true;
  late int _seed = ref.read(settingsProvider).appearance.seedColor;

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
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final (:arabic, :words, :source, :reference) = widget.text;
    final colors = AscendTheme.accent(_seed, _look == .dark ? .dark : .light);
    final (paper, ink) = _look == .colored
        ? (colors.primary, colors.onPrimary)
        : (colors.surface, colors.onSurface);
    const size = 36.0;
    return SheetBody(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: Space.md,
        children: [
          SectionHeading(l10n.asImage),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.36,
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
          if (_look == .colored)
            AccentPicker(
              appearance: appearance.copyWith(seedColor: _seed),
              shown: _seed,
              onPicked: (seed) => setState(() => _seed = seed),
            ),
          if (arabic != null && words != null)
            SettingSwitch(
              title: l10n.withTranslation,
              value: _withWords,
              onChanged: (on) => setState(() => _withWords = on),
            ),
          FileButtons(make: _draw),
        ],
      ),
    );
  }
}
