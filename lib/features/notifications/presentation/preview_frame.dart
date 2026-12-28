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

/// The hours and minutes in any digits, without AM or PM.
final _clock = RegExp(r'\p{Nd}+\P{Nd}\p{Nd}+', unicode: true);

/// [time] without AM or PM, as the notification writes the times of a day side
/// by side.
String clockOf(String time) => _clock.stringMatch(time) ?? time;

/// [time] with AM or PM in small letters, as the widgets write the times of a
/// day side by side.
TextSpan timeBesideOthers(String time, TextStyle style) {
  final clock = _clock.firstMatch(time);
  if (clock == null) return TextSpan(text: time, style: style);
  final marker = TextStyle(fontSize: style.fontSize! * 0.7);
  return TextSpan(
    style: style,
    children: [
      TextSpan(text: time.substring(0, clock.start), style: marker),
      TextSpan(text: clock[0]),
      TextSpan(text: time.substring(clock.end), style: marker),
    ],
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
