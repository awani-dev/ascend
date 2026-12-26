import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/north_finder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phone.dart';

void main() {
  test('north is found at once, however the phone is held', () {
    for (final (tilt, screen) in [
      (0.0, 0),
      (30.0, 0),
      (60.0, 0),
      (85.0, 0),
      (100.0, 0),
      (0.0, 90),
      (0.0, 180),
      (0.0, 270),
    ]) {
      final phone = SimulatedPhone()
        ..azimuth = 40
        ..tilt = tilt
        ..screenDegrees = screen
        ..move(0.1);
      // The picture is turned on a phone that lies on its side.
      final seen = (phone.sample!.degrees - screen + 360) % 360;
      expect(seen, closeTo(40, 1.5), reason: 'tilt $tilt, screen $screen');
      expect(phone.sample!.errorDegrees, lessThan(20));
    }
  });

  test('leaning to the side does not turn it', () {
    for (final roll in [-25.0, 25.0]) {
      final phone = SimulatedPhone()
        ..azimuth = 200
        ..roll = roll
        ..move(0.5);
      expect(phone.error, lessThan(1.5));
    }
  });

  test('it follows a quick turn without trailing', () {
    final phone = SimulatedPhone()..move(1);
    for (final azimuth in [170.0, -170.0]) {
      expect(phone.move(1, azimuth: azimuth), lessThan(2));
    }
  });

  test('turning the phone finds its own magnetism', () {
    // What the system believes is 16 microtesla off, 30 degrees at the start.
    final phone =
        SimulatedPhone(systemError: [12, 9, -6], calibration: Calibration.poor)
          ..azimuth = 40
          ..move(1);
    expect(phone.error, greaterThan(25));
    expect(phone.sample!.errorDegrees, greaterThan(phone.error));
    phone
      ..move(1.5, azimuth: 130)
      ..move(1);
    expect(phone.error, lessThan(2));
    expect(phone.sample!.errorDegrees, lessThan(16));
  });

  test('a system that is wrong about itself is corrected too', () {
    final phone = SimulatedPhone(systemError: [12, 9, -6])
      ..move(1)
      ..figureEight()
      ..move(2);
    expect(phone.error, lessThan(4));
    expect(phone.sample!.errorDegrees, greaterThan(phone.error));
  });

  test('a new word of the system on its magnetism is heard', () {
    const own = [306.0, -190.0, 61.0];
    final phone =
        SimulatedPhone(systemError: [12, 9, -6], calibration: Calibration.poor)
          ..move(1)
          ..systemBias = own
          ..calibration = Calibration.good
          ..move(3);
    expect(phone.error, lessThan(3));
  });

  test('beside a magnet the direction from before is kept', () {
    final phone = SimulatedPhone()
      ..move(1)
      ..move(2, azimuth: 90)
      ..move(1);
    // On a desk with a laptop, where the needle would swing by 49 degrees.
    expect(phone.move(1, disturbance: [18, -12, 3]), lessThan(2));
    expect(phone.move(30, azimuth: 60), lessThan(8));
    expect(phone.sample!.errorDegrees, lessThan(20));
  });

  test('a start beside a magnet is not trusted, and soon forgotten', () {
    // As measured on a desk: 13 across instead of 27, and too steep.
    final phone = SimulatedPhone()
      ..disturbance = [11, -20, 2.5]
      ..move(1);
    expect(phone.sample!.isDisturbed, isTrue);
    expect(phone.sample!.errorDegrees, greaterThan(20));
    final reading = CompassReading.from(phone.sample!, earthField);
    expect(reading.isReliable, isFalse);
    expect(reading.hasMagnetNearby, isTrue);
    phone
      ..move(1, disturbance: [0, 0, 0])
      ..move(4);
    expect(phone.sample!.isDisturbed, isFalse);
    expect(phone.error, lessThan(3));
    expect(phone.sample!.errorDegrees, lessThan(20));
  });

  test('the larger cause of doubt is blamed', () {
    CompassReading read(SimulatedPhone phone) =>
        CompassReading.from(phone.sample!, earthField);
    // It might be the phone itself, until that was moved about.
    final magnet = SimulatedPhone()
      ..disturbance = [0, 7, 0]
      ..move(2);
    expect(read(magnet).isReliable, isFalse);
    expect(read(magnet).hasMagnetNearby, isFalse);
    magnet.figureEight();
    expect(read(magnet).isReliable, isFalse);
    expect(read(magnet).hasMagnetNearby, isTrue);
    final phone = SimulatedPhone(
      systemError: [0, 5.5, 0],
      calibration: Calibration.poor,
    )..move(2);
    expect(read(phone).isReliable, isFalse);
    expect(read(phone).hasMagnetNearby, isFalse);
  });

  test('a rough direction beside a weak magnet is worth showing', () {
    var kept = 0;
    var shown = 0;
    for (var seed = 1; seed <= 60; seed++) {
      final way = seed * 2.4;
      final phone = SimulatedPhone(seed: seed)
        ..disturbance = [9 * sin(way), 9 * cos(way), 5 * sin(way * 3)]
        ..move(1);
      final reading = CompassReading.from(phone.sample!, earthField);
      if (!reading.isApproximate) continue;
      shown++;
      if (phone.error <= reading.errorDegrees!) kept++;
    }
    expect(shown, greaterThan(20));
    expect(kept / shown, greaterThan(0.9));
  });

  test('a real phone that is wrong about itself is not taken for a magnet', () {
    // Recorded from a phone without a magnet near. It lies flat and is turned
    // about, and the system is 9 microtesla off through the screen, though it
    // calls itself exact. After 25 seconds the phone is tilted.
    final rows = (jsonDecode(
      File('test/fixtures/phone_flat_then_tilted.json').readAsStringSync(),
    ) as List).cast<List<Object?>>();
    final finder = NorthFinder();
    var unsure = 0;
    var blamed = 0;
    for (final row in rows) {
      final [seconds, x, y, z, w, ...magnet] = [
        for (final value in row) (value! as num).toDouble(),
      ];
      final sample = finder.add(
        (
          seconds: seconds,
          rotation: [x, y, z, w],
          knowsNorth: false,
          screenDegrees: 0,
          field: magnet.sublist(0, 3),
          bias: magnet.sublist(3),
        ),
        Calibration.good,
        earthField,
      )!;
      final reading = CompassReading.from(sample, earthField);
      expect(reading.isReliable || reading.isApproximate, isTrue);
      if (!reading.isReliable) unsure++;
      if (reading.hasMagnetNearby) blamed++;
      if (seconds < 24) {
        // Where north is, by a fit to the whole recording.
        final ahead = atan2(2 * (x * y - z * w), 1 - 2 * (x * x + z * z));
        final north = (ahead * 180 / pi - sample.degrees + 360) % 360;
        expect(north, closeTo(138, 8), reason: '$seconds');
      }
      if (seconds > 32) expect(reading.isReliable, isTrue, reason: '$seconds');
    }
    expect(blamed / unsure, lessThan(0.15));
  });

  test('it promises no more than it keeps while carried about', () {
    var kept = 0;
    var asked = 0;
    for (var seed = 1; seed <= 12; seed++) {
      final phone = SimulatedPhone(systemError: [2, -2, 1], seed: seed)
        ..move(1);
      for (var i = 0; i < 6; i++) {
        phone.wander(5, 5);
        asked++;
        if (phone.error <= phone.sample!.errorDegrees!) kept++;
      }
    }
    expect(kept / asked, greaterThan(0.9));
  });

  test('without a gyroscope the direction is that of the phone', () {
    final phone = SimulatedPhone(hasGyroscope: false)
      ..azimuth = 40
      ..move(1);
    expect(phone.sample!.degrees, closeTo(40, 0.1));
    expect(phone.sample!.isDisturbed, isFalse);
    phone.move(2, disturbance: [11, -20, 2.5]);
    expect(phone.sample!.isDisturbed, isTrue);
    expect(phone.sample!.errorDegrees, greaterThan(20));
  });

  test('nothing is said before the field has spoken', () {
    final phone = SimulatedPhone();
    expect(
      phone.finder.add(
        (
          seconds: 0,
          rotation: [0, 0, 0, 1],
          knowsNorth: false,
          screenDegrees: 0,
          field: null,
          bias: null,
        ),
        Calibration.good,
        earthField,
      ),
      isNull,
    );
  });
}
