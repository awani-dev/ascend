import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer as the previews show it, or null without a place.
({String name, String time, String countdown})? watchUpcoming(
  WidgetRef ref,
  Formatter format,
) {
  final next = ref.watch(prayerPositionProvider)?.next;
  final place = ref.watch(settingsProvider.select((s) => s.place));
  if (next == null || place == null) return null;
  return (
    name: format.prayer(next.prayer, weekday: next.day.weekday),
    time: format.time(next.at, place.zoneId),
    countdown: format.countdown(next.at.difference(ref.watch(nowProvider))),
  );
}

/// The date and the city, as far as they are shown.
List<String> surfaceDetails(
  WidgetRef ref,
  Formatter format, {
  required bool hijri,
  required bool place,
}) {
  final settings = ref.watch(settingsProvider);
  final today = ref.watch(hijriTodayProvider);
  return [
    if (hijri && today != null) format.hijri(today),
    if (place) ?settings.place?.nameFor(settings.display.language.code),
  ];
}

/// Marks its child as a picture of something outside the app.
class PreviewFrame extends StatelessWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Semantics(
      container: true,
      label: context.l10n.preview,
      child: ExcludeSemantics(child: child),
    ),
  );
}

/// [start] on one line, with [end] at the other side.
class PreviewEnds extends StatelessWidget {
  const new({required this.start, this.end, super.key});
  final Widget start;
  final Widget? end;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      children: [
        Expanded(
          child: DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: start,
          ),
        ),
        if (end case final end?) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.55),
            child: FittedBox(fit: BoxFit.scaleDown, child: end),
          ),
        ],
      ],
    ),
  );
}
