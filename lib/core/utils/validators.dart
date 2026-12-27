class AppValidators {
  AppValidators._();

  /// Validates human weight input in kilograms (realistic bounds 30kg - 300kg).
  static bool isValidWeight(double? weightKg) {
    if (weightKg == null) return true; // Null weight is allowed when skipping weight entry
    return weightKg >= 30.0 && weightKg <= 300.0;
  }

  /// Validates human height in centimeters (realistic bounds 100cm - 250cm).
  static bool isValidHeightCm(double? heightCm) {
    if (heightCm == null) return false;
    return heightCm >= 100.0 && heightCm <= 250.0;
  }

  /// Validates water intake in litres (0.0L - 10.0L).
  static bool isValidWaterLitres(double? water) {
    if (water == null) return false;
    return water >= 0.0 && water <= 10.0;
  }

  /// Validates sleep hours (0.0 - 24.0).
  static bool isValidSleepHours(double? hours) {
    if (hours == null) return false;
    return hours >= 0.0 && hours <= 24.0;
  }

  /// Validates mood or productivity scale (1 - 5).
  static bool isValidScale1To5(int? val) {
    if (val == null) return false;
    return val >= 1 && val <= 5;
  }
}
