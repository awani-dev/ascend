import 'package:material_ui/material_ui.dart';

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
