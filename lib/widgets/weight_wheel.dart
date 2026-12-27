import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/units.dart';

/// Two 3D drums, one for whole numbers and one for tenths.
/// [onChanged] fires when a drum comes to rest.
class WeightWheel extends StatefulWidget {
  final double kg;
  final WeightUnit unit;
  final ValueChanged<double> onChanged;
  final Color color;

  const WeightWheel({super.key, required this.kg, required this.unit, required this.onChanged, this.color = AppColors.ink});

  @override
  State<WeightWheel> createState() => _WeightWheelState();
}

class _WeightWheelState extends State<WeightWheel> {
  late int _tenths = _read();
  late final _whole = FixedExtentScrollController(initialItem: _tenths ~/ 10 - widget.unit.min);
  late final _decimal = FixedExtentScrollController(initialItem: _tenths % 10);

  int _read() => (widget.unit.fromKg(widget.kg) * 10).round().clamp(widget.unit.min * 10, widget.unit.max * 10 + 9);

  @override
  void dispose() {
    _whole.dispose();
    _decimal.dispose();
    super.dispose();
  }

  void _spin(int tenths) {
    if (tenths == _tenths) return;
    Haptics.tick();
    setState(() => _tenths = tenths);
  }

  void _nudge(int by) {
    final next = (_tenths + by).clamp(widget.unit.min * 10, widget.unit.max * 10 + 9);
    _whole.jumpToItem(next ~/ 10 - widget.unit.min);
    _decimal.jumpToItem(next % 10);
    _tenths = next;
    widget.onChanged(widget.unit.toKg(next / 10));
  }

  @override
  Widget build(BuildContext context) {
    Widget drum(FixedExtentScrollController c, int count, String Function(int) text, int selected, ValueChanged<int> onItem, double width) => SizedBox(
          width: width,
          child: ListWheelScrollView.useDelegate(
            controller: c,
            itemExtent: 56,
            physics: const FixedExtentScrollPhysics(),
            perspective: 0.006,
            diameterRatio: 1.25,
            onSelectedItemChanged: onItem,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: count,
              builder: (_, i) => Center(
                child: Text(text(i), style: display(i == selected ? 50 : 32, color: widget.color.withValues(alpha: i == selected ? 1 : 0.42))),
              ),
            ),
          ),
        );

    return Semantics(
      label: 'Weight',
      value: '${(_tenths / 10).toStringAsFixed(1)} ${widget.unit.name}',
      increasedValue: ((_tenths + 1) / 10).toStringAsFixed(1),
      decreasedValue: ((_tenths - 1) / 10).toStringAsFixed(1),
      onIncrease: () => _nudge(1),
      onDecrease: () => _nudge(-1),
      excludeSemantics: true,
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (_) {
          widget.onChanged(widget.unit.toKg(_tenths / 10));
          return true;
        },
        // Keep the page behind from scrolling along.
        child: SizedBox(
          height: 156,
          child: MediaQuery.withNoTextScaling(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                drum(_whole, widget.unit.max - widget.unit.min + 1, (i) => '${i + widget.unit.min}', _tenths ~/ 10 - widget.unit.min,
                    (i) => _spin((i + widget.unit.min) * 10 + _tenths % 10), 112),
                Text('.', style: display(50, color: widget.color)),
                drum(_decimal, 10, (i) => '$i', _tenths % 10, (i) => _spin(_tenths ~/ 10 * 10 + i), 52),
                const SizedBox(width: 6),
                Text(widget.unit.name, style: display(24, color: widget.color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
