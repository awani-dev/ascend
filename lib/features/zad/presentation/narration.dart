import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/sharing/presentation/image_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The words of the Prophet ﷺ, never without where they are reported.
class Narration extends StatelessWidget {
  const new({
    required this.text,
    required this.source,
    required this.reference,
    super.key,
  });

  final String text;
  final String source;
  final HadithReference reference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: titleStyle(theme.textTheme.titleLarge)
              ?.copyWith(height: 1.6, fontWeight: FontWeight.w400),
        ),
        HadithSource(source: source, reference: reference, isCentered: true),
        Center(
          child: ImageButton(place: TextPlace.athkar, (
            arabic: null,
            latin: null,
            words: text,
            source: source,
            wordsSource: null,
            reward: null,
            reference: reference,
          )),
        ),
      ],
    );
  }
}
