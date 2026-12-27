/// Weights are always stored in kilograms and only shown in the chosen unit.
enum WeightUnit {
  kg(1, 30, 300),
  lb(2.2046226218, 66, 660);

  final double perKg;
  final int min;
  final int max;

  const WeightUnit(this.perKg, this.min, this.max);

  double fromKg(double kg) => kg * perKg;
  double toKg(double value) => value / perKg;

  String number(double kg) => fromKg(kg).toStringAsFixed(1);
  String format(double kg) => '${number(kg)} $name';
}
