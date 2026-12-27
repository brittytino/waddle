import 'package:flutter/services.dart';

class AppHaptics {
  AppHaptics._();

  /// Light tap feedback for toggling habits, changing wheel values, or slider ticks.
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium impact for button taps and screen transitions.
  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  /// Heavy impact for destructive actions or important confirmations.
  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  /// Success haptic pattern for saving daily check-in or hitting a milestone.
  static Future<void> successPattern() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.lightImpact();
  }

  /// Selection click feedback for picker wheels and segment selectors.
  static Future<void> selectionClick() async {
    await HapticFeedback.selectionClick();
  }
}
