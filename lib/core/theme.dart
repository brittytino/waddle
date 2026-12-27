import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colours shared with the website (site/src/style.css).
class AppColors {
  AppColors._();

  static const ink = Color(0xFF10141C);
  static const cream = Color(0xFFFFF4E0);
  static const red = Color(0xFFFF6F52);
  static const yellow = Color(0xFFFFD84A);
  static const green = Color(0xFF4FDCAE);
  static const blue = Color(0xFF2F8DFF);
  static const violet = Color(0xFF7A4DFF);

  static const _stops = [Color(0xFFE8412C), Color(0xFFF0701F), Color(0xFFC98A00), Color(0xFF5D9411), Color(0xFF0F8F63)];

  /// The logo's gauge: red at 0, green at 1.
  static Color gauge(double t) {
    final x = t.clamp(0.0, 1.0) * (_stops.length - 1);
    final i = x.floor().clamp(0, _stops.length - 2);
    return Color.lerp(_stops[i], _stops[i + 1], x - i)!;
  }

  /// The visible side of a slab: the same colour in shade.
  static Color side(Color c) => Color.lerp(c, ink, 0.3)!;
}

const displayFont = 'BagelFatOne';

TextStyle display(double size, {Color? color}) => TextStyle(fontFamily: displayFont, fontSize: size, height: 1.12, color: color);
TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w500}) =>
    TextStyle(fontFamily: 'Outfit', fontSize: size, height: 1.35, fontWeight: weight, color: color);

ThemeData appTheme(Brightness brightness, {bool black = false}) {
  final dark = brightness == Brightness.dark;
  final ground = !dark ? Colors.white : black ? Colors.black : AppColors.ink;
  final card = dark ? const Color(0xFF1D2433) : const Color(0xFFF1F3F8);
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.blue, brightness: brightness).copyWith(
    primary: dark ? AppColors.yellow : const Color(0xFF155CB4),
    onPrimary: dark ? AppColors.ink : Colors.white,
    surface: ground,
    onSurface: dark ? const Color(0xFFF6F3EC) : AppColors.ink,
    onSurfaceVariant: dark ? const Color(0xFFB9C0CF) : const Color(0xFF4A5262),
    surfaceContainer: card,
    surfaceContainerHigh: card,
    outlineVariant: dark ? const Color(0xFF323B4E) : const Color(0xFFD5DAE5),
  );
  final base = ThemeData(brightness: brightness, colorScheme: scheme, fontFamily: 'Outfit', scaffoldBackgroundColor: ground);
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: ground,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: display(24, color: scheme.onSurface),
      systemOverlayStyle: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: ground),
    ),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, contentTextStyle: body(15, color: scheme.onInverseSurface)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      hintStyle: body(16, color: scheme.onSurfaceVariant),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    sliderTheme: const SliderThemeData(trackHeight: 10),
  );
}
