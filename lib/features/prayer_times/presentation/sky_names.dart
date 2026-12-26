import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the names readable near the sun and in the light along the horizon.
/// One is close to the letters and one is soft around them.
const skyNameShadows = [
  Shadow(color: Color(0x990B0F1F), blurRadius: 3),
  Shadow(color: Color(0xCC0B0F1F), blurRadius: 8),
];

/// Where the names of the prayers stand, one for each of [marks], which are
/// fractions of the way. A name keeps clear of the way, of the sun at [now] and
/// of each other. Null where there is no room: the times are in the
/// list below too.
List<Rect?> placeSkyNames(
  SkyPath path, {
  required List<double> marks,
  required List<Size> sizes,
  required double now,
}) {
  final sun = path.at(now);
  final room = Rect.fromLTRB(
    6,
    path.size.height - path.height,
    path.size.width - 6,
    // Below that is the page.
    path.size.height - 24,
  );
  final names = List<Rect?>.filled(marks.length, null);

  bool isFree(Rect name) {
    final near = Offset(
      sun.dx.clamp(name.left, name.right),
      sun.dy.clamp(name.top, name.bottom),
    );
    return room.expandToInclude(name) == room &&
        (near - sun).distance >= _sunRoom &&
        !names.nonNulls.any((other) => other.inflate(2).overlaps(name));
  }

  // The prayer the sun is on matters most, so it picks its place first.
  final onSun = marks.indexWhere(
    (mark) => (path.at(mark) - sun).distance < _sunRoom,
  );
  for (final index in {
    if (onSun >= 0) onSun,
    ...marks.indexed.map((m) => m.$1),
  }) {
    names[index] = _placesAround(
      path,
      marks[index],
      sizes[index],
    ).where(isFree).firstOrNull;
  }
  return names;
}

/// The sun, and a little air around it.
const _sunRoom = 24.0;

/// Next to the dot, or further away while the sun is there.
const _distances = [8.0, 34.0];

/// Places for a name of this [size], the best one first.
Iterable<Rect> _placesAround(SkyPath path, double mark, Size size) sync* {
  final Offset(:dx, :dy) = path.at(mark);
  if ((mark - path.noon).abs() < 0.07) {
    for (final distance in _distances) {
      yield Offset(dx - size.width / 2, dy + distance) & size;
    }
    return;
  }
  // The way climbs until noon and falls after it. Over its outer side and under
  // its inner side a name never lies on it.
  final isOuterLeft = (mark < path.noon) != path.rightToLeft;
  double left(double distance, {required bool isLeft}) =>
      isLeft ? dx - distance - size.width : dx + distance;
  for (final distance in _distances) {
    yield Offset(left(distance, isLeft: isOuterLeft), dy - size.height - 1) &
        size;
  }
  for (final distance in _distances) {
    yield Offset(left(distance, isLeft: !isOuterLeft), dy + 1) & size;
  }
  // Near the edge of the page there is only room above.
  yield Offset(dx - size.width / 2, dy - _distances.last - size.height) & size;
}
