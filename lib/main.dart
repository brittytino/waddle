import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/state/settings_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline notifications & timezones
  await NotificationService().init();

  // Lock orientation to portrait for a clean, consistent personal OS experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style system navigation and status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: Project70App(),
    ),
  );
}

class Project70App extends ConsumerWidget {
  const Project70App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final settingsState = settingsAsync.asData?.value;

    // Automatically sync reminder schedule with local offline settings
    ref.listen(settingsProvider, (previous, next) {
      next.whenData((_) {
        final repo = ref.read(settingsRepositoryProvider);
        ref.read(notificationServiceProvider).syncWithSettings(repo);
      });
    });

    final isAmoled = settingsState?.isAmoled ?? false;
    final themeMode = isAmoled
        ? ThemeMode.dark
        : (settingsState?.themeMode ?? ThemeMode.dark);
    final darkThemeToUse = isAmoled ? AppTheme.amoledTheme : AppTheme.darkTheme;

    // Dynamically adapt System UI Overlay Style based on Theme Mode & AMOLED
    final bgColor = isAmoled
        ? Colors.black
        : (themeMode == ThemeMode.light ? AppColors.lightBackground : AppColors.background);
    final iconBrightness = themeMode == ThemeMode.light ? Brightness.dark : Brightness.light;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        systemNavigationBarColor: bgColor,
        systemNavigationBarIconBrightness: iconBrightness,
      ),
    );

    return MaterialApp.router(
      title: 'Project 70',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: darkThemeToUse,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
