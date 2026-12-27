import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;
import 'package:waddle/core/dates.dart';
import 'package:waddle/core/listening.dart';
import 'package:waddle/core/movement.dart';
import 'package:waddle/core/plan.dart';
import 'package:waddle/core/profile.dart';
import 'package:waddle/core/schedule.dart';
import 'package:waddle/core/summary.dart';
import 'package:waddle/data/database.dart';
import 'package:waddle/data/providers.dart';
import 'package:waddle/services/claude.dart';
import 'package:waddle/services/map_store.dart';
import 'package:waddle/services/music.dart';
import 'package:waddle/services/reminders.dart';
import 'package:waddle/services/watch_sync.dart';

final now = DateTime(2026, 3, 11, 10); // a Wednesday

class _Quiet extends Reminders {
  @override
  Future<void> sync(Profile profile, {Set<Reminder> doneToday = const {}, List<DayLog> days = const [], List<Session> sessions = const []}) async {}
}

class _Keys extends KeyStore {
  String? key = 'test-key-that-is-not-real';
  @override
  Future<String?> read() async => key;
  @override
  Future<void> write(String? k) async => key = k;
}

Session session(String kind, DateTime at, {int seconds = 1800, double metres = 0, Map<String, dynamic> info = const {}}) =>
    Session(startedAt: at.millisecondsSinceEpoch, kind: kind, date: isoOf(at), seconds: seconds, metres: metres, kcal: 100, data: jsonEncode(info));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => clock = () => now);
  tearDown(() => clock = DateTime.now);

  group('maps', () {
    late MapStore store;
    var asked = 0;
    var online = true;
    setUp(() {
      asked = 0;
      online = true;
      store = MapStore(sqlite3.openInMemory(), (t) async {
        asked++;
        if (!online) throw const SocketException('off');
        return Uint8List.fromList(gzip.encode([t.z, 1, 2, 3]));
      });
    });
    tearDown(() => store.dispose());

    test('a city is downloaded once, drawn offline, and can be removed', () async {
      await store.download(name: 'Chennai', lat: 13.08, lon: 80.27, km: 3);
      final a = store.areas.single;
      expect((a.done, a.tiles, store.problem), (a.tiles, asked, null));
      expect((store.covers(13.09, 80.27), store.covers(13.2, 80.27)), (true, false));
      online = false;
      expect(await store.tile(MapStore.tilesFor(13.08, 80.27, 3).last, online: true), [14, 1, 2, 3]);
      expect(await store.tile((z: 14, x: 1, y: 1), online: true), null);

      // A second area shares tiles, and those survive.
      online = true;
      clock = () => now.add(const Duration(minutes: 1));
      await store.download(name: 'Next door', lat: 13.09, lon: 80.28, km: 3);
      expect(asked, lessThan(2 * a.tiles));
      store.remove(store.areas.firstWhere((x) => x.name == 'Chennai'));
      expect(MapStore.tilesFor(13.09, 80.28, 3).every(store.has), true);
      expect(MapStore.tilesFor(13.08, 80.27, 3).every(store.has), false);
    });

    test('a stopped download carries on where it was', () async {
      var tired = true;
      store.addListener(() {
        if (tired && (store.active?.done ?? 0) >= 16) store.stop();
      });
      Future<void> go() => store.download(name: 'Pune', lat: 18.52, lon: 73.85, km: 8);
      await go();
      final first = store.areas.single;
      expect(first.done, inInclusiveRange(16, first.tiles - 1));
      expect(store.covers(18.52, 73.85), false);
      tired = false;
      await go();
      expect((store.areas.single.done, asked, store.covers(18.52, 73.85)), (first.tiles, first.tiles, true));
    });

    test('a large area comes in parts, never more than the server allows', () async {
      var (now_, most, bytes) = (0, 0, 0);
      store.dispose();
      store = MapStore(sqlite3.openInMemory(), (_) async {
        if (++now_ > most) most = now_;
        await Future<void>.delayed(Duration.zero);
        now_--;
        bytes += 200000;
        return Uint8List(200000);
      });
      Future<void> go() => store.download(name: 'Delhi', lat: 28.6, lon: 77.2, km: 25);
      await go();
      final a = store.areas.single;
      expect((a.done < a.tiles, bytes <= 50000000, most), (true, true, 4));
      expect(store.has(MapStore.tilesFor(28.6, 77.2, 1).last), true, reason: 'the centre comes first');
      for (var i = 0; i < 4 && store.areas.single.done < a.tiles; i++) {
        await go();
      }
      expect(store.covers(28.6, 77.2), true);
    });

    test('24,000 places, found with or without accents', () async {
      final all = parseCities(File('assets/data/cities.gz').readAsBytesSync());
      expect(all.length, greaterThan(24000));
      expect(findCities(all, 'zurich').first.country, 'Switzerland');
      expect(findCities(all, 'chenn').first.name, 'Chennai');
      expect(findCities(all, 'x'), isEmpty);
    });
  });

  group('flexible days', () {
    const walk = Slot('w', 'walk', 'Morning walk', Habit.everyDay, 420), gym = Slot('g', 'gym', 'Evening gym', [1, 3, 5], 1110);
    Profile of(Map<String, String> more) => Profile({'plan': const Plan(slots: [walk, gym]).encode(), ...more});

    test('a time can change, a turn can move, and any order counts', () {
      expect(turnsOn(of({}), todayIso).map((t) => t.slot.id), ['w', 'g']);
      expect(turnsOn(of({}), '2026-03-12').map((t) => t.slot.id), ['w']);
      final early = const DayChange().timed('g', 390);
      expect(turnsOn(of({DayChange.key(todayIso): early.encode()}), todayIso).map((t) => t.slot.id), ['g', 'w']);
      final done = turnsOn(of({}), todayIso, [session('walk', DateTime(2026, 3, 11, 20))]);
      expect([for (final t in done) t.done != null], [true, false]);
      final moved = const DayChange().movedTo('w', '2026-03-12').movedTo('g', '2026-03-12');
      expect(movedAway(of({DayChange.key(todayIso): moved.encode()})), {todayIso});
      expect(movedAway(of({DayChange.key(todayIso): moved.reset('w').encode()})), isEmpty);
    });

    test('moving to tomorrow is saved on both days', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final c = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db), remindersProvider.overrideWithValue(_Quiet())]);
      await db.setSettings(of({}).values);
      final t = turnsOn(of({}), todayIso).last;
      await c.read(journalProvider).moveTurn(t, todayIso, '2026-03-12');
      final p = Profile(await db.allSettings());
      expect(turnsOn(p, todayIso).last.movedTo, '2026-03-12');
      expect(turnsOn(p, '2026-03-12').map((t) => t.slot.kind), ['walk', 'gym']);
      c.dispose();
      await db.close();
    });
  });

  group('watch', () {
    test('Health Connect: new workouts once, gaps filled, typed values kept', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final c = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db), remindersProvider.overrideWithValue(_Quiet())]);
      await db.setSettings({'onboarding_completed': 'true', 'plan': Plan.starter.encode()});
      await db.saveDay(emptyDay('2026-03-10', Plan.starter).copyWith(weightKg: const Value(90), stepCount: 100));
      await db.saveSession(session('run', DateTime(2026, 3, 10, 7), metres: 5000));
      Map<String, dynamic> w(String id, int type, DateTime at, {double? metres}) => {
            'id': id, 'type': type, 'title': '', 'app': 'Garmin Connect', 'start': at.millisecondsSinceEpoch,
            'end': at.millisecondsSinceEpoch + 1800000, 'metres': metres, 'kcal': 300.0, 'heart': 141, 'top': 170, 'route': 'yes',
          };
      final data = <String, dynamic>{
        'workouts': [w('a', 56, DateTime(2026, 3, 10, 7, 1), metres: 5010), w('b', 8, DateTime(2026, 3, 10, 18), metres: 12000), w('c', 70, DateTime(2026, 3, 9, 18))],
        'steps': [{'date': '2026-03-10', 'steps': 8200}, {'date': '2026-01-01', 'steps': 9000}],
        'sleep': [{'date': '2026-03-10', 'hours': 7.4}],
        'weight': [{'date': '2026-03-10', 'kg': 95.0}],
      };
      final sync = c.read(watchSyncProvider);
      expect(await sync.take(data), 2, reason: 'the run is already there');
      expect(await sync.take(data), 0);
      final ride = (await db.allSessions()).firstWhere((s) => s.kind == 'ride');
      expect((ride.metres, ride.kcal, ride.info['heart'], ride.info['health']), (12000, 300, 141, 'b'));
      final day = (await db.day('2026-03-10'))!;
      expect((day.stepCount, day.sleepHours, day.weightKg), (8200, 7.5, 90));
      expect(await db.day('2026-01-01'), null);

      final gpx = utf8.encode(gpxOf('walk', DateTime(2026, 3, 8, 7), [for (var i = 0; i <= 60; i++) Point(47 + i * 0.0002, 8, i * 15, heart: 100)]));
      final added = await sync.addFile('walk.gpx', gpx);
      expect((added!.kind, added.seconds, added.info['heart']), ('walk', 900, 100));
      expect(decodeRoute((await db.route(added.startedAt))!).length, 61);
      expect(await sync.addFile('walk.gpx', gpx), null);
      c.dispose();
      await db.close();
    });
  });

  group('music', () {
    late Directory temp;
    setUp(() {
      temp = Directory.systemTemp.createTempSync('waddle');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => temp.path);
    });
    tearDown(() => temp.deleteSync(recursive: true));

    Future<String> backup(void Function(Database) fill, [String name = 'Music Database']) async {
      final path = '${temp.path}/in.db';
      final db = sqlite3.open(path);
      fill(db);
      db.close();
      final zip = Archive()..addFile(ArchiveFile.bytes(name, File(path).readAsBytesSync()));
      final out = File('${temp.path}/backup.zip')..writeAsBytesSync(ZipEncoder().encode(zip));
      return out.path;
    }

    test('a SimpMusic backup gives songs at the right local time', () async {
      final at = DateTime.utc(2026, 3, 11, 7, 5).millisecondsSinceEpoch;
      final path = await backup((db) => db.execute('''
        CREATE TABLE song (videoId TEXT, title TEXT, artistName TEXT);
        CREATE TABLE playback_event (videoId TEXT, timestamp INTEGER, listenedSecond INTEGER);
        INSERT INTO song VALUES ('x', 'Vaathi Coming', '["Anirudh","Gana"]');
        INSERT INTO playback_event VALUES ('x', $at, 200), ('gone', $at, 5);
      '''));
      final play = (await readSimpMusic(path)).single;
      expect((play.title, play.artist, play.seconds), ('Vaathi Coming', 'Anirudh, Gana', 200));
      expect(DateTime.fromMillisecondsSinceEpoch(play.at), DateTime(2026, 3, 11, 7, 5));
      final l = Listening.of([play], [session('walk', DateTime(2026, 3, 11, 7))]);
      expect(l.moving.single.title, 'Vaathi Coming');
      expect(temp.listSync().whereType<Directory>(), isEmpty, reason: 'the copied database is gone again');

      final db = AppDatabase(NativeDatabase.memory());
      await db.savePlays([play]);
      await db.savePlays([play]);
      expect((await db.allPlays()).length, 1);
      await db.close();
    });

    test('other files are refused with a plain message', () async {
      final notZip = File('${temp.path}/a.zip')..writeAsStringSync('hello');
      await expectLater(readSimpMusic(notZip.path), throwsFormatException);
      await expectLater(readSimpMusic(await backup((db) => db.execute('CREATE TABLE a (b)'), 'other')), throwsFormatException);
      await expectLater(readSimpMusic(await backup((db) => db.execute('CREATE TABLE song (videoId, title, artistName)'))), throwsFormatException);
    });
  });

  test('a database from version 6 gains the music table and keeps its days', () async {
    final dir = Directory.systemTemp.createTempSync('waddle');
    final file = File('${dir.path}/a.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.saveDay(emptyDay(todayIso, Plan.starter).copyWith(weightKg: const Value(90)));
    await db.close();
    sqlite3.open(file.path)
      ..execute('DROP TABLE plays; PRAGMA user_version = 6;')
      ..close();
    db = AppDatabase(NativeDatabase(file));
    await db.savePlays(const [Play(at: 1, title: 'a', artist: 'b', seconds: 3)]);
    expect(((await db.allDays()).single.weightKg, (await db.allPlays()).length), (90, 1));
    await db.close();
    dir.deleteSync(recursive: true);
  });

  group('Claude', () {
    test('private things stay out of the summary unless ticked', () {
      final plan = const Plan(habits: [Habit('walk', 'Walk 30 minutes', 'walk'), Habit('adult', 'No porn', 'shield')]);
      final profile = Profile({'user_name': 'Samira', 'height_cm': '172', 'start_weight_kg': '104', 'target_weight_kg': '82', 'manifesto_text': 'For my kids', 'plan': plan.encode()});
      final days = [
        for (var i = 9; i >= 0; i--)
          emptyDay(isoOf(addDays(now, -i)), plan).withAnswer('slip-adult', 'bored').copyWith(weightKg: Value(100 - 0.1 * (9 - i)), notes: const Value('secret note'), habitsDone: '["walk"]'),
      ];
      final sessions = [session('run', DateTime(2026, 3, 10, 7), metres: 5000, info: {'heart': 150})];
      final standard = summaryFor(profile, days, sessions, window: 30, share: {for (final s in Share.values) if (s.standard) s});
      for (final hidden in ['Samira', 'porn', 'slip', 'secret', 'kids', 'bored']) {
        expect(standard.toLowerCase().contains(hidden.toLowerCase()), false, reason: hidden);
      }
      for (final shown in ['82', 'Walk 30 minutes: kept on 100%', '5.00 km', 'heart rate 150']) {
        expect(standard, contains(shown));
      }
      final all = summaryFor(profile, days, sessions, window: 30, share: Share.values.toSet());
      expect((all.contains('No porn'), all.contains('secret note'), all.contains('Samira')), (true, true, false));
    });

    test('a conversation: streamed, repeated unchanged, and honest about problems', () async {
      final asked = <Map<String, dynamic>>[];
      final headers = <String?>[];
      var mode = 'ok';
      final server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((r) async {
        asked.add(jsonDecode(await utf8.decodeStream(r)) as Map<String, dynamic>);
        headers.add(r.headers.value('x-api-key'));
        void send(Map<String, dynamic> e) => r.response.write('event: ${e['type']}\ndata: ${jsonEncode(e)}\n\n');
        Map<String, dynamic> block(int i, Map<String, dynamic> b) => {'type': 'content_block_start', 'index': i, 'content_block': b};
        Map<String, dynamic> delta(int i, Map<String, dynamic> d) => {'type': 'content_block_delta', 'index': i, 'delta': d};
        if (mode == '401') {
          r.response.statusCode = 401;
          r.response.write('{"type":"error","error":{"type":"authentication_error","message":"invalid x-api-key"}}');
        } else {
          r.response.headers.contentType = ContentType('text', 'event-stream', charset: 'utf-8');
          send({'type': 'message_start', 'message': <String, dynamic>{}});
          send(block(0, {'type': 'thinking', 'thinking': '', 'signature': ''}));
          send(delta(0, {'type': 'signature_delta', 'signature': 'sig=='}));
          send(block(1, {'type': 'text', 'text': ''}));
          send(delta(1, {'type': 'text_delta', 'text': 'Walk '}));
          send({'type': 'ping'});
          send(delta(1, {'type': 'text_delta', 'text': 'today ✓'}));
          if (mode == 'busy') {
            send({'type': 'error', 'error': {'type': 'overloaded_error', 'message': 'Overloaded'}});
          } else if (mode != 'cut') {
            send({'type': 'message_delta', 'delta': {'stop_reason': mode == 'refusal' ? 'refusal' : 'end_turn'}});
            send({'type': 'message_stop'});
          }
        }
        await r.response.close();
      });
      // The test binding replaces HttpClient with one that never connects.
      await HttpOverrides.runWithHttpOverrides(() async {
        final db = AppDatabase(NativeDatabase.memory());
        final keys = _Keys();
        final uri = Uri.parse('http://127.0.0.1:${server.port}/');
        final chat = ClaudeChat(db, keys, endpoint: uri);
        await chat.ask('What now?', log: 'my log');
        expect((chat.problem?.text, chat.lines.last.text, chat.busy), (null, 'Walk today ✓', false));
        expect((asked.single['model'], asked.single['stream'], headers.single), ('claude-opus-5-6', true, keys.key));

        // A network that takes the connection and drops it, such as a hotel sign-in page.
        final wall = await ServerSocket.bind('127.0.0.1', 0);
        wall.listen((s) => s.destroy());
        final cut = ClaudeChat(AppDatabase(NativeDatabase.memory()), keys, endpoint: Uri.parse('https://127.0.0.1:${wall.port}/'));
        await cut.ask('Hello?', log: '');
        expect(cut.problem?.text, startsWith('No connection'));
        expect(cut.lines, isEmpty);
        await wall.close();

        // Continues after a restart; the log it began with and the thinking block go back unchanged.
        final again = ClaudeChat(db, keys, endpoint: uri);
        await again.load();
        await again.ask('And then?', log: 'a newer log');
        expect(asked.last['system'], asked.first['system']);
        expect((asked.last['messages'] as List).take(1), asked.first['messages']);
        expect((asked.last['messages'] as List)[1], {
          'role': 'assistant',
          'content': [{'type': 'thinking', 'thinking': '', 'signature': 'sig=='}, {'type': 'text', 'text': 'Walk today ✓'}],
        });

        for (final (m, words) in [('401', 'did not accept'), ('busy', 'busy'), ('cut', 'dropped'), ('refusal', 'declined')]) {
          mode = m;
          await again.ask('Hello?', log: '');
          expect(again.problem!.text, contains(words), reason: m);
          expect(again.lines.length, 4, reason: 'the unanswered question is taken back');
        }
        expect(jsonEncode(await db.allSettings()), isNot(contains(keys.key!)));
        await again.clear();
        expect(again.empty, true);
        await db.close();
      }, _RealHttp());
      await server.close(force: true);
    });
  });
}

class _RealHttp extends HttpOverrides {}
