import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:waddle/core/movement.dart';
import 'package:waddle/services/heart.dart';
import 'package:waddle/services/watch_files.dart';

void main() {
  Uint8List text(String s) => Uint8List.fromList(utf8.encode(s));

  test('a GPX file comes back as it was written', () {
    final points = [for (var i = 0; i <= 100; i++) Point(47 + i * 0.0001, 8, i * 5, alt: 400.0 + i, heart: 130 + i % 7)];
    final w = readWorkout('a.gpx', text(gpxOf('run', DateTime(2026, 5, 1, 7), points)));
    expect((w.kind, w.start, w.seconds, w.points.length), ('run', DateTime(2026, 5, 1, 7), 500, 101));
    expect(w.metres, closeTo(1112, 2));
    expect((w.top, w.points.last.alt), (136, 500));
  });

  test('TCX', () {
    final w = readWorkout('a.tcx', text('''<?xml version="1.0"?><TrainingCenterDatabase xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2"><Activities><Activity Sport="Biking"><Lap StartTime="2026-05-01T05:00:00Z"><TotalTimeSeconds>600</TotalTimeSeconds><DistanceMeters>4000</DistanceMeters><Calories>90</Calories><Track>
<Trackpoint><Time>2026-05-01T05:00:00Z</Time><Position><LatitudeDegrees>47</LatitudeDegrees><LongitudeDegrees>8</LongitudeDegrees></Position><HeartRateBpm><Value>101</Value></HeartRateBpm></Trackpoint>
<Trackpoint><Time>2026-05-01T05:10:00Z</Time><Position><LatitudeDegrees>47.036</LatitudeDegrees><LongitudeDegrees>8</LongitudeDegrees></Position><HeartRateBpm><Value>141</Value></HeartRateBpm></Trackpoint>
</Track></Lap></Activity></Activities></TrainingCenterDatabase>'''));
    expect((w.kind, w.seconds, w.metres, w.kcal, w.heart, w.points.length), ('ride', 600, 4000, 90, 121, 2));
  });

  test('FIT', () {
    // The smallest useful file: a session message and points every ten seconds.
    int semicircles(double d) => (d / 180 * (1 << 31)).round();
    final d = BytesBuilder();
    void u32(int v) => d.add((ByteData(4)..setInt32(0, v, Endian.little)).buffer.asUint8List());
    void u16(int v) => d.add((ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List());
    final start = DateTime.utc(2026, 5, 1, 5).difference(DateTime.utc(1989, 12, 31)).inSeconds;
    d.add([0x40, 0, 0, 18, 0, 1, 5, 1, 0]); // definition: session
    d.add([0x00, 2]); // cycling
    d.add([0x41, 0, 0, 20, 0, 5, 253, 4, 0x86, 0, 4, 0x85, 1, 4, 0x85, 2, 2, 0x84, 3, 1, 0x02]); // definition: record
    for (var i = 0; i <= 60; i++) {
      d.addByte(0x01);
      u32(start + i * 10);
      u32(semicircles(47 + i * 0.0005));
      u32(semicircles(8));
      u16((400 + 500) * 5);
      d.addByte(120 + i % 3);
    }
    final body = d.toBytes();
    final file = Uint8List.fromList([14, 0x20, 0, 0, ...(ByteData(4)..setUint32(0, body.length, Endian.little)).buffer.asUint8List(), ...ascii.encode('.FIT'), 0, 0, ...body, 0, 0]);
    final w = readWorkout('a.fit', file);
    expect((w.kind, w.start, w.seconds, w.points.length), ('ride', DateTime.utc(2026, 5, 1, 5).toLocal(), 600, 61));
    expect(w.metres, closeTo(3336, 5));
    expect((w.points.last.alt, w.top), (400, 122));
  });

  test('anything else is refused with a plain message', () {
    for (final junk in ['hello', '<gpx></gpx>', '']) {
      expect(() => readWorkout('a.gpx', text(junk)), throwsFormatException);
    }
    expect(() => readWorkout('a.fit', Uint8List.fromList(List.filled(40, 7))), throwsFormatException);
  });

  test('heart rate messages', () {
    expect(beatsFrom(Uint8List.fromList([0, 72])), 72);
    expect(beatsFrom(Uint8List.fromList([1, 0x2c, 0x00])), 44);
    expect(beatsFrom(Uint8List.fromList([0, 0])), isNull);
    expect(beatsFrom(Uint8List(0)), isNull);
  });
}
