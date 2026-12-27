import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart' hide Block;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'core/dates.dart';
import 'core/haptics.dart';
import 'core/theme.dart';
import 'data/providers.dart';
import 'screens/body_form.dart';
import 'screens/claude.dart';
import 'screens/game.dart';
import 'screens/history.dart';
import 'screens/log.dart';
import 'screens/maps.dart';
import 'screens/move.dart';
import 'screens/music.dart';
import 'screens/onboarding.dart';
import 'screens/plan_form.dart';
import 'screens/progress.dart';
import 'screens/settings.dart';
import 'screens/today.dart';
import 'screens/tools.dart';
import 'screens/track.dart';
import 'screens/watch.dart';
import 'screens/week.dart';
import 'services/tracker.dart';
import 'services/watch_sync.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['BagelFatOne', 'Outfit']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });
  runApp(const ProviderScope(child: WaddleApp()));
}

class WaddleApp extends ConsumerStatefulWidget {
  const WaddleApp({super.key});

  @override
  ConsumerState<WaddleApp> createState() => _WaddleAppState();
}

class _WaddleAppState extends ConsumerState<WaddleApp> with WidgetsBindingObserver {
  late final GoRouter _router = GoRouter(
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => _Shell(shell),
        branches: [
          for (final (path, screen) in const [
            ('/today', TodayScreen()),
            ('/move', MoveScreen()),
            ('/progress', ProgressScreen()),
            ('/settings', SettingsScreen()),
          ])
            StatefulShellBranch(routes: [GoRoute(path: path, builder: (_, __) => screen)]),
        ],
      ),
      GoRoute(path: '/log/:date', builder: (_, s) => LogScreen(key: ValueKey(s.pathParameters['date']), date: s.pathParameters['date']!)),
      GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
      GoRoute(path: '/track/:kind', builder: (_, s) => TrackScreen(kind: s.pathParameters['kind']!)),
      GoRoute(path: '/session/:id', builder: (_, s) => SessionScreen(id: int.tryParse(s.pathParameters['id']!) ?? 0, fresh: s.uri.queryParameters['new'] == '1')),
      GoRoute(path: '/gym', builder: (_, __) => const GymScreen()),
      GoRoute(path: '/focus', builder: (_, __) => const FocusScreen()),
      GoRoute(path: '/urge', builder: (_, __) => const UrgeScreen()),
      GoRoute(path: '/game', builder: (_, __) => const GameScreen()),
      GoRoute(path: '/plan', builder: (_, __) => const PlanScreen()),
      GoRoute(path: '/week', builder: (_, __) => const WeekScreen()),
      GoRoute(path: '/maps', builder: (_, __) => const MapsScreen()),
      GoRoute(path: '/watch', builder: (_, __) => const WatchScreen()),
      GoRoute(path: '/music', builder: (_, __) => const MusicScreen()),
      GoRoute(path: '/claude', builder: (_, __) => const AskClaudeScreen()),
      GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(path: '/body', builder: (_, __) => const BodyScreen()),
    ],
  );
  String _date = todayIso;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(journalProvider).syncReminders();
    ref.read(journalProvider).settleFocus();
    ref.read(liveTrackProvider).recover();
    _syncWatch();
  }

  /// New workouts from the watch show up when the app is opened.
  Future<void> _syncWatch() async {
    try {
      await ref.read(watchSyncProvider).sync();
    } catch (e) {
      debugPrint('Health Connect: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(journalProvider).settleFocus();
      _syncWatch();
    }
    // Opened again on a new day: show the new day.
    if (state == AppLifecycleState.resumed && _date != todayIso) {
      setState(() => _date = todayIso);
      ref.invalidate(daysProvider);
      ref.read(journalProvider).syncReminders();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(profileProvider);
    final profile = async.value;
    Haptics.enabled = profile?.haptics ?? true;

    return MaterialApp.router(
      title: 'Waddle',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark, black: profile?.theme == 'amoled'),
      themeMode: profile?.themeMode ?? ThemeMode.system,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'GB'), Locale('en', 'US')],
      routerConfig: _router,
      builder: (context, child) {
        if (profile == null) return Loading(error: async.error);
        // Setup covers the whole app, so no route can be reached before it is done.
        if (!profile.ready) return Navigator(onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => const OnboardingScreen()));
        return child!;
      },
    );
  }
}

class _Shell extends StatelessWidget {
  final StatefulNavigationShell shell;

  const _Shell(this.shell);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget tab(int i, IconData icon, String label) {
      final on = shell.currentIndex == i;
      final color = on ? scheme.primary : scheme.onSurfaceVariant;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: InkResponse(
            onTap: () {
              Haptics.tap();
              shell.goBranch(i, initialLocation: on);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(scale: on ? 1.15 : 1, duration: const Duration(milliseconds: 180), curve: Curves.easeOutBack, child: Icon(icon, size: 23, color: color)),
                const SizedBox(height: 3),
                Text(label, maxLines: 1, style: body(13, color: color, weight: on ? FontWeight.w700 : FontWeight.w500)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: shell,
      bottomNavigationBar: ColoredBox(
        color: scheme.surfaceContainer,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Row(
                children: [
                  tab(0, LucideIcons.house, 'Today'),
                  tab(1, LucideIcons.footprints, 'Move'),
                  Semantics(
                    button: true,
                    label: 'Log today',
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () {
                        Haptics.tap();
                        context.push('/log/$todayIso');
                      },
                      child: Transform.translate(
                        offset: const Offset(0, -14),
                        child: Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.yellow, width: 4),
                            boxShadow: [BoxShadow(color: AppColors.side(AppColors.yellow), offset: const Offset(0, 5))],
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipOval(child: Image.asset('logo.png')),
                              const Positioned(
                                right: -5,
                                bottom: -3,
                                child: CircleAvatar(radius: 12, backgroundColor: AppColors.yellow, child: Icon(LucideIcons.plus, size: 17, color: AppColors.ink)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  tab(2, LucideIcons.chartLine, 'Progress'),
                  tab(3, LucideIcons.settings, 'Settings'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
