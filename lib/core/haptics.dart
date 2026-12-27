import 'package:flutter/services.dart';

class Haptics {
  Haptics._();

  static bool enabled = true;

  static void tick() => enabled ? HapticFeedback.selectionClick() : null;
  static void tap() => enabled ? HapticFeedback.lightImpact() : null;
}
