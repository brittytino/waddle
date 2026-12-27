import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:waddle/core/dates.dart';
import 'package:waddle/core/movement.dart';
import 'package:waddle/core/plan.dart';
import 'package:waddle/core/logic.dart';
import 'package:waddle/core/plugins.dart';
import 'package:waddle/core/profile.dart';
import 'package:waddle/data/database.dart';
import 'package:waddle/data/providers.dart';
import 'package:waddle/main.dart';
import 'package:waddle/core/schedule.dart';
import 'package:waddle/services/claude.dart';
import 'package:waddle/services/map_store.dart';
import 'package:waddle/services/reminders.dart';
import 'package:waddle/services/tracker.dart';
import 'package:waddle/widgets/street_layer.dart';

/// Set WADDLE_SHOTS to a folder to also save a picture of every screen.
final _shots = Platform.environment['WADDLE_SHOTS'];

/// Set WADDLE_LIVE to the file live_map_test.dart made, and the pictures have real streets.
final _streets = Platform.environment['WADDLE_LIVE'];

class _NoReminders extends Reminders {
  @override
  Future<void> askPermission() async {}
  @override
  Future<void> sync(Profile profile, {Set<Reminder> doneToday = const {}, List<DayLog> days = const [], List<Session> sessions = const []}) async {}
  @override
  Future<void> timer(DateTime? at, String title, String body) async {}
}

AppDatabase memoryDb() => AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

final fullPlan = [for (final n in ['Workouts', 'Study and work', 'Screen time', 'Self-control']) Plugin.all.firstWhere((p) => p.name == n)].fold(Plan.starter, (p, plugin) => plugin.addTo(p));

class _FakeGps extends Gps {
  final fixes = StreamController<Fix>.broadcast();
  @override
  Future<String?> prepare() async => null;
  @override
  Stream<Fix> positions(String? title) => fixes.stream;
}

class _NoKey extends KeyStore {
  static String? key;
  @override
  Future<String?> read() async => key;
}

const week = [Slot('w', 'walk', 'Morning walk', Habit.everyDay, 420), Slot('g', 'gym', 'Evening gym', Habit.everyDay, 1110)];

/// A made-up loop.
String loop(double metres, int seconds) => encodeRoute([
      for (var i = 0; i <= 80; i++)
        Point(11.0126 + math.sin(i / 80 * 2 * math.pi) * metres / 700000, 76.955 + (1 - math.cos(i / 80 * 2 * math.pi)) * metres / 900000 + math.sin(i / 9) * 0.0002, i * seconds ~/ 80),
    ]);

/// Ten weeks of made-up history.
Future<AppDatabase> filledDb({String theme = 'dark', String unit = 'kg'}) async {
  final db = memoryDb();
  final plan = fullPlan.copyWith(slots: week);
  await db.savePlays([for (var i = 0; i < 300; i++) Play(at: addDays(DateTime.now(), -i ~/ 6).copyWith(hour: 7, minute: 12 + i % 6 * 4).millisecondsSinceEpoch, title: 'Song ${i % 13}', artist: 'Artist ${i % 4}', seconds: 200)]..sort((a, b) => a.at.compareTo(b.at)));
  await db.setSettings({
    'onboarding_completed': 'true', 'user_name': 'Sam', 'height_cm': '172', 'start_weight_kg': '104', 'target_weight_kg': '82',
    'theme_mode': theme, 'weight_unit': unit, 'plan': plan.encode(), 'manifesto_text': 'To play football with my kids again.',
  });
  for (var i = 70; i >= 0; i--) {
    if (i % 11 == 5) continue;
    var d = emptyDay(isoOf(addDays(DateTime.now(), -i)), fullPlan).copyWith(
      weightKg: Value(97.4 + i * 0.09 + (i * 7 % 5 - 2) * 0.17),
      habitsDone: '[${[for (final (n, h) in fullPlan.habits.indexed) if ((i + n * 3) % 4 != 0) '"${h.id}"'].join(',')}]',
      waterLitres: 1.5 + i % 4 * 0.5, stepCount: 5200 + i * 1300 % 5400, sleepHours: 6 + i % 4 * 0.5,
    );
    d = d.withNumber('study', 1 + i % 3 * 1.0).withNumber('activeMinutes', 20 + i % 4 * 10).withNumber('screen', 2.5 + i % 3 * 0.5).withAnswer('workoutType', 'Leg Day');
    await db.saveDay(d.copyWith(score: scoreOf(d)));
    final at = addDays(DateTime.now(), -i).copyWith(hour: 7, minute: 10);
    Session s(String kind, {int seconds = 1800, double metres = 0, Map<String, dynamic> info = const {}, int plus = 0}) =>
        Session(startedAt: at.millisecondsSinceEpoch + plus, kind: kind, date: d.date, seconds: seconds, metres: metres, kcal: 210, data: jsonEncode(info));
    if (i % 5 == 1) await db.saveSession(s(i % 2 == 0 ? 'run' : 'walk', metres: 3240, seconds: 1920, info: {'moving': 1840, 'climb': 34, 'heart': 128, 'top': 151, 'best': {'1000': 540 + i}, 'songs': [[4, 'A song with quite a long name indeed', 'Somebody'], [230, 'Another', '']]}), route: loop(3240, 1920));
    if (i % 7 == 2) await db.saveSession(s('gym', seconds: 2700, info: {'name': 'Full body A', 'sets': {'Squat': [[60, 8], [60, 8], [62.5, 6]], 'Bench press': [[40, 8], [40, 8]]}}));
    if (i % 6 == 3) await db.saveSession(s('urge', info: {'what': 'doom', 'won': i % 4 != 1, if (i % 4 == 1) 'trigger': 'In bed with the phone'}));
  }
  return db;
}

Future<void> start(WidgetTester t, AppDatabase db, {Gps? gps, Size size = const Size(390, 844), double textScale = 1, bool still = true}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  addTearDown(db.close);
  await t.pumpWidget(RepaintBoundary(
    key: const ValueKey('shot'),
    child: ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), remindersProvider.overrideWithValue(_NoReminders()), gpsProvider.overrideWithValue(gps ?? _FakeGps()), keyStoreProvider.overrideWithValue(_NoKey()),
        mapStoreProvider.overrideWith((_) async => MapStore(_streets == null ? sqlite3.openInMemory() : sqlite3.open(_streets!), (_) async => throw const SocketException('offline')))],
      child: const WaddleApp(),
    ),
  ));
  await t.runAsync(() => precacheImage(const AssetImage('logo.png'), t.element(find.byType(WaddleApp))));
  // The penguin never stands still, so only a still app settles.
  if (still) return await t.pumpAndSettle().then((_) {});
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

Future<void> shot(WidgetTester t, String name) async {
  if (_shots == null) return;
  if (_streets != null && find.byType(StreetLayer).evaluate().isNotEmpty) {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }
  await t.runAsync(() async {
    final image = await t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot'))).toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$_shots/$name.png').writeAsBytes(png!.buffer.asUint8List());
  });
}

/// Scrolls through the whole page so that everything is laid out once.
Future<void> scrollThrough(WidgetTester t, String name) async {
  await shot(t, name);
  for (var i = 1; i < 14; i++) {
    final s = t.state<ScrollableState>(find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable().first).position;
    if (s.pixels >= s.maxScrollExtent) break;
    s.jumpTo((s.pixels + 600).clamp(0, s.maxScrollExtent));
    await t.pumpAndSettle();
    await shot(t, '$name-$i');
  }
}

Finder tab(String name) => find.descendant(of: find.byType(InkResponse), matching: find.text(name));

void main() {
  setUpAll(() async {
    for (final (family, path) in [('Outfit', 'assets/fonts/Outfit.ttf'), ('BagelFatOne', 'assets/fonts/BagelFatOne.ttf')]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
    // Material icons ship with the Flutter SDK.
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    final manifest = await rootBundle.loadString('FontManifest.json');
    final icons = RegExp(r'"family":"(packages/lucide_icons_flutter/Lucide)".*?"asset":"([^"]+)"').firstMatch(manifest);
    if (icons != null) await (FontLoader(icons[1]!)..addFont(rootBundle.load(icons[2]!))).load();
  });

  for (final (theme, unit, size, scale) in [
    ('dark', 'kg', const Size(390, 844), 1.0),
    ('light', 'lb', const Size(390, 844), 1.0),
    ('dark', 'lb', const Size(320, 640), 1.5),
  ]) {
    testWidgets('all screens fit: $theme, $unit, ${size.width.round()} wide, text x$scale', (t) async {
      final db = await filledDb(theme: theme, unit: unit);
      await start(t, db, size: size, textScale: scale);
      final tag = '$theme-${size.width.round()}';
      await scrollThrough(t, '$tag-today');
      for (final name in ['Move', 'Progress', 'Settings']) {
        await t.tap(tab(name));
        await t.pumpAndSettle();
        await scrollThrough(t, '$tag-${name.toLowerCase()}');
      }
      final gymDay = (await db.allSessions()).lastWhere((s) => s.kind == 'gym');
      final walk = (await db.allSessions()).lastWhere((s) => s.isRoute);
      for (final (path, name) in [
        ('/log/$todayIso', 'log'), ('/history', 'history'), ('/game', 'game'), ('/focus', 'focus'), ('/urge', 'urge'), ('/gym', 'gym'), ('/track/run', 'track'),
        ('/week', 'week'), ('/maps', 'maps'), ('/watch', 'watch'), ('/music', 'music'), ('/claude', 'claude'), ('/chat', 'chat'),
        ('/session/${walk.startedAt}', 'route'), ('/session/${gymDay.startedAt}', 'workout'),
      ]) {
        GoRouter.of(t.element(find.byType(Scaffold).hitTestable().first)).push(path);
        await t.pumpAndSettle();
        await scrollThrough(t, '$tag-$name');
        await t.pageBack();
        await t.pumpAndSettle();
      }
      for (final (title, name) in [('Habits, goals and plugins', 'plan'), ('You and your goal', 'body')]) {
        t.state<ScrollableState>(find.byType(Scrollable).hitTestable().first).position.jumpTo(0);
        await t.pumpAndSettle();
        await t.tap(find.text(title));
        await t.pumpAndSettle();
        await scrollThrough(t, '$tag-$name');
        await t.pageBack();
        await t.pumpAndSettle();
      }
    });
  }

  testWidgets('a new user sets up any weight, their plan and a plugin', (t) async {
    final db = memoryDb();
    await start(t, db);
    await shot(t, 'setup-1');
    await t.tap(find.text('Get started'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Ana');
    await t.tap(find.text('Pounds'));
    await t.pumpAndSettle();
    expect(find.textContaining('to lose'), findsOneWidget);
    await scrollThrough(t, 'setup-2');
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    for (final s in ['I go to the gym for a week, then stop', 'I sit at a desk all day', 'I watch porn and want to stop']) {
      await t.tap(find.text(s));
      await t.pumpAndSettle();
    }
    await shot(t, 'setup-struggles');
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Reading'), 300, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('Reading'));
    await t.pumpAndSettle();
    await shot(t, 'setup-3');
    await t.tap(find.descendant(of: find.ancestor(of: find.text('Reading'), matching: find.byType(ExpansionTile)), matching: find.byType(Switch)));
    await t.pumpAndSettle();
    await t.tap(find.text('Start day one'));
    await t.pumpAndSettle();
    expect(find.textContaining('Ana'), findsOneWidget);
    final profile = Profile(await db.allSettings());
    expect((profile.ready, profile.unit.name, profile.plan.has('reading')), (true, 'lb', true));
    expect(profile.plan.habits.firstWhere((h) => h.id == 'workout').days, [1, 3, 5]);
    expect((profile.plan.has('adult'), profile.plan.has('breaks'), profile.deskBreaks), (true, true, true));
    expect((await db.allDays()).single.weightKg, 80);
  });

  testWidgets('quick taps all count and a full day scores 100', (t) async {
    final db = memoryDb();
    await db.setSettings({'onboarding_completed': 'true', 'plan': Plan(habits: Habit.suggestions.sublist(0, 3)).encode()});
    await start(t, db, still: false);
    for (final h in Habit.suggestions.take(3)) {
      final tile = find.text(h.label);
      final list = t.state<ScrollableState>(find.byType(Scrollable).first).position;
      while (tile.evaluate().isEmpty) {
        list.jumpTo(list.pixels + 200);
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.ensureVisible(tile);
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(tile);
    }
    await t.pump(const Duration(seconds: 1));
    final day = (await db.allDays()).single;
    expect((day.done.length, day.score), (3, 100));
  });

  testWidgets('log: steps, typing a number, a choice and notes are saved', (t) async {
    final db = memoryDb();
    await db.setSettings({'onboarding_completed': 'true', 'plan': Plugin.all[0].addTo(const Plan(water: 2)).encode()});
    await start(t, db);
    await t.tap(find.bySemanticsLabel('Log today'));
    await t.pumpAndSettle();
    final list = find.byType(Scrollable).hitTestable().first;
    await t.tap(find.text('Add weight'));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListWheelScrollView).first, const Offset(0, -112));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.bySemanticsLabel('More Water'), 200, scrollable: list);
    await t.tap(find.bySemanticsLabel('More Water'));
    await t.tap(find.bySemanticsLabel('More Water'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Leg Day'), 200, scrollable: list);
    await t.tap(find.text('Leg Day'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.bySemanticsLabel('More Active minutes'), 200, scrollable: list);
    await t.pumpAndSettle();
    await t.tap(find.text('Not set').hitTestable().last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, '9999');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.textContaining('Enter a number from'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '45');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byIcon(LucideIcons.laugh), 200, scrollable: list);
    await t.scrollUntilVisible(find.byType(TextField), 200, scrollable: list);
    await t.enterText(find.byType(TextField), 'Good day');
    await t.pageBack(); // leaving without closing the keyboard still saves
    await t.pumpAndSettle();
    final d = (await db.allDays()).single;
    expect((d.waterLitres, d.answer('workoutType'), d.number('activeMinutes'), d.notes), (0.5, 'Leg Day', 45.0, 'Good day'));
    expect(d.weightKg, greaterThan(80));
  });

  testWidgets('make your own tracker', (t) async {
    final db = memoryDb();
    await db.setSettings({'onboarding_completed': 'true', 'plan': const Plan().encode()});
    await start(t, db);
    await t.tap(tab('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Habits, goals and plugins'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Make your own tracker'), 400, scrollable: find.byType(Scrollable).hitTestable().first);
    await t.pumpAndSettle();
    await t.tap(find.text('Make your own tracker'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(find.text('Give it a name'), findsOneWidget);
    await t.enterText(find.byType(TextField).at(0), 'Stairs');
    await t.enterText(find.byType(TextField).at(1), 'floors');
    await t.enterText(find.byType(TextField).at(2), '10');
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    final tracker = Profile(await db.allSettings()).plan.trackers.single;
    expect((tracker.label, tracker.goalText), ('Stairs', 'Goal 10 floors'));
  });

  testWidgets('a walk is measured, saved and ticked off', (t) async {
    final db = memoryDb();
    final gps = _FakeGps();
    var now = DateTime(2026, 3, 11, 18);
    clock = () => now;
    addTearDown(() => clock = DateTime.now);
    await db.setSettings({'onboarding_completed': 'true', 'plan': const Plan(habits: [Habit('walk', 'Walk 30 minutes', 'walk')]).encode()});
    await start(t, db, gps: gps);
    await t.tap(find.text('Walk now'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    for (var i = 0; i <= 90; i++) {
      gps.fixes.add(Fix(11 + i * 0.0001, 76.96, 5));
      await t.pump(const Duration(milliseconds: 5));
      now = now.add(const Duration(seconds: 10));
    }
    // A break: the drive home in between is neither measured nor timed.
    await t.tap(find.text('Pause'));
    await t.pumpAndSettle();
    now = now.add(const Duration(minutes: 20));
    gps.fixes.add(const Fix(11.2, 76.96, 5));
    await t.tap(find.text('Go on'));
    await t.pumpAndSettle();
    gps.fixes.add(const Fix(11.2, 76.96, 5));
    await t.pump(const Duration(seconds: 1));
    await shot(t, 'live-track');
    // Written down along the way, so a crash would not lose it.
    expect((await db.allSettings())['live_route'], isNotEmpty);
    expect(find.text('0:01'), findsNothing, reason: 'the drive is not a speed');
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    final s = (await db.allSessions()).single;
    expect(s.metres, closeTo(1001, 3));
    expect(s.seconds, 910);
    expect((await db.allDays()).single.done, {'walk'});
    expect((await db.allSettings())['live_route'], '');
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Moved today'), findsOneWidget);
  });

  testWidgets('a recording survives the app being closed', (t) async {
    final db = memoryDb();
    await db.setSettings({
      'onboarding_completed': 'true', 'plan': const Plan().encode(),
      'live_route': jsonEncode({'kind': 'run', 'start': DateTime.now().millisecondsSinceEpoch - 3600000, 'seconds': 600, 'points': loop(2000, 600)}),
    });
    await start(t, db);
    await t.tap(tab('Move'));
    await t.pumpAndSettle();
    await t.tap(find.text('Run in progress. Open it'));
    await t.pumpAndSettle();
    expect((find.text('Paused'), find.text('10:00')).$2, findsOneWidget);
  });

  testWidgets('gym: sets are saved with weight', (t) async {
    final db = memoryDb();
    await db.setSettings({'onboarding_completed': 'true', 'plan': const Plan(habits: [Habit('workout', 'Exercise', 'dumbbell')]).encode()});
    await start(t, db);
    await t.ensureVisible(find.text('Focus'));
    await t.tap(find.descendant(of: find.byType(Row), matching: find.text('Gym')).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Full body A'));
    await t.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byTooltip('More weight of Squat, set 1'));
    }
    await t.tap(find.byType(Checkbox).first);
    await t.pumpAndSettle();
    await shot(t, 'live-gym');
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    final s = (await db.allSessions()).single;
    expect(s.info['sets'], {'Squat': [[10, 8]]});
    expect((await db.allDays()).single.done, {'workout'});
  });

  testWidgets('urge help, and an honest answer to the evening question', (t) async {
    final db = memoryDb();
    clock = () => DateTime(2026, 3, 11, 21);
    addTearDown(() => clock = DateTime.now);
    final plan = Plan(habits: [Plugin.habit('adult'), Plugin.habit('doom')]);
    await db.setSettings({'onboarding_completed': 'true', 'plan': plan.encode()});
    await db.saveDay(emptyDay('2026-03-10', plan).copyWith(habitsDone: '["adult","doom"]'));
    await start(t, db);
    expect(find.text('Did you stay away from porn today?'), findsOneWidget);
    await shot(t, 'check');
    await t.tap(find.text('Yes'));
    await t.pumpAndSettle();
    expect(find.text('Did you stay away from scrolling today?'), findsOneWidget);
    await t.tap(find.text('No'));
    await t.pumpAndSettle();
    await shot(t, 'slip');
    await t.tap(find.text('Bored'));
    await t.pumpAndSettle();
    expect(find.textContaining('Did you stay away'), findsNothing);
    final day = (await db.day('2026-03-11'))!;
    expect(day.done, {'adult'});
    expect(day.answer('slip-doom'), 'Bored');
    await t.tap(find.text('Urge'));
    await t.pumpAndSettle();
    await t.tap(find.text('Porn'));
    await t.pumpAndSettle();
    await shot(t, 'urge-live');
    await t.ensureVisible(find.text('It passed'));
    await t.tap(find.text('It passed'));
    await t.pumpAndSettle();
    await shot(t, 'urge-won');
    expect((await db.allSessions()).last.won, true);
  });
}
