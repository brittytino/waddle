import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/dashboard/ui/dashboard_screen.dart';
import '../../features/progress/ui/progress_screen.dart';
import '../../features/history/ui/history_screen.dart';
import '../../features/insights/ui/insights_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/settings/ui/personal_goals_screen.dart';
import '../../features/settings/ui/appearance_theme_screen.dart';
import '../../features/settings/ui/application_guide_screen.dart';
import '../../features/settings/ui/personal_profile_screen.dart';
import '../../features/settings/ui/notifications_settings_screen.dart';
import '../../features/settings/ui/reports_export_screen.dart';
import '../../features/settings/ui/backup_screen.dart';
import '../../features/settings/ui/about_screen.dart';
import '../../features/checkin/ui/checkin_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../shared/widgets/p70_bottom_nav.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNav');
final _dashboardNavKey = GlobalKey<NavigatorState>(debugLabel: 'dashboardNav');
final _progressNavKey = GlobalKey<NavigatorState>(debugLabel: 'progressNav');
final _historyNavKey = GlobalKey<NavigatorState>(debugLabel: 'historyNav');
final _insightsNavKey = GlobalKey<NavigatorState>(debugLabel: 'insightsNav');

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return P70BottomNavScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardNavKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _progressNavKey,
            routes: [
              GoRoute(
                path: '/progress',
                name: 'progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _historyNavKey,
            routes: [
              GoRoute(
                path: '/history',
                name: 'history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _insightsNavKey,
            routes: [
              GoRoute(
                path: '/insights',
                name: 'insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Settings Routes
      GoRoute(
        path: '/settings',
        name: 'settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'personal',
            name: 'settings_personal',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const PersonalProfileScreen(),
          ),
          GoRoute(
            path: 'goals',
            name: 'settings_goals',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const PersonalGoalsScreen(),
          ),
          GoRoute(
            path: 'appearance',
            name: 'settings_appearance',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const AppearanceThemeScreen(),
          ),
          GoRoute(
            path: 'notifications',
            name: 'settings_notifications',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const NotificationsSettingsScreen(),
          ),
          GoRoute(
            path: 'reports',
            name: 'settings_reports',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const ReportsExportScreen(),
          ),
          GoRoute(
            path: 'backup',
            name: 'settings_backup',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const BackupScreen(),
          ),
          GoRoute(
            path: 'guide',
            name: 'settings_guide',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const ApplicationGuideScreen(),
          ),
          GoRoute(
            path: 'about',
            name: 'settings_about',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const AboutScreen(),
          ),
        ],
      ),
      // Daily Check-in Modal Flow
      GoRoute(
        path: '/checkin',
        name: 'checkin',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final dateIso = state.uri.queryParameters['date'] ?? '';
          return CustomTransitionPage(
            key: state.pageKey,
            child: CheckinScreen(dateIso: dateIso),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(0.0, 1.0);
              const end = Offset.zero;
              const curve = Curves.easeOutQuart;
              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
    ],
  );
}
