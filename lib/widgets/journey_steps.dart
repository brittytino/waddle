import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/units.dart';
import 'depth.dart';

/// The way from the start weight down (or up) to the goal as a flight of 3D steps,
/// with the penguin standing where you are now.
class JourneySteps extends StatelessWidget {
  final double startKg;
  final double goalKg;
  final double progress; // 0..1
  final WeightUnit unit;

  const JourneySteps({super.key, required this.startKg, required this.goalKg, required this.progress, required this.unit});

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${(progress * 100).round()} percent of the way to your goal',
        child: SizedBox(
          height: 172,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
            duration: Duration(milliseconds: reduceMotion(context) ? 0 : 1400),
            curve: Curves.easeInOutCubic,
            builder: (context, p, penguin) => LayoutBuilder(
              builder: (context, box) {
                final layout = _Steps(box.biggest, up: goalKg > startKg);
                final foot = layout.footAt(p);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(size: box.biggest, painter: _StepsPainter(layout, p, unit.fromKg(startKg), unit.fromKg(goalKg))),
                    Positioned(left: foot.dx - 26, top: foot.dy - 50, child: penguin!),
                  ],
                );
              },
            ),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.cream, width: 3)),
              child: ClipOval(child: Image.asset('logo.png', fit: BoxFit.cover)),
            ),
          ),
        ),
      );
}

class _Steps {
  static const count = 7;
  static const depth = Offset(14, -11); // how far each top face recedes
  final Size size;
  final bool up;

  const _Steps(this.size, {required this.up});

  double get width => (size.width - depth.dx) / count;
  double topOf(int i) => 62 + (up ? count - 1 - i : i) * (size.height - 62 - 34) / (count - 1);
  Offset _foot(int i) => Offset(i * width + width / 2 + depth.dx / 2, topOf(i) + depth.dy / 2);

  /// Hops from step to step as [p] goes from 0 to 1.
  Offset footAt(double p) {
    final s = p * (count - 1);
    final i = s.floor().clamp(0, count - 2);
    final f = s - i;
    return Offset.lerp(_foot(i), _foot(i + 1), f)! - Offset(0, math.sin(f * math.pi) * 9);
  }
}

class _StepsPainter extends CustomPainter {
  final _Steps layout;
  final double progress;
  final double from;
  final double to;

  _StepsPainter(this.layout, this.progress, this.from, this.to);

  @override
  void paint(Canvas canvas, Size size) {
    const d = _Steps.depth;
    for (var i = 0; i < _Steps.count; i++) {
      final f = i / (_Steps.count - 1);
      final reached = f <= progress + 0.001;
      final color = reached ? Color.lerp(AppColors.gauge(f), AppColors.yellow, 0.45 - f * 0.3)! : AppColors.cream;
      final l = i * layout.width;
      final r = l + layout.width;
      final t = layout.topOf(i);
      final b = size.height;
      canvas.drawPath(
        Path()..addPolygon([Offset(r, t), Offset(r, t) + d, Offset(r, b) + d, Offset(r, b)], true),
        Paint()..color = Color.lerp(color, AppColors.ink, 0.42)!,
      );
      canvas.drawRect(Rect.fromLTRB(l, t, r + 0.4, b), Paint()..color = Color.lerp(color, AppColors.ink, 0.1)!);
      canvas.drawPath(
        Path()..addPolygon([Offset(l, t), Offset(r, t), Offset(r, t) + d, Offset(l, t) + d], true),
        Paint()..color = Color.lerp(color, Colors.white, 0.4)!,
      );
      final label = TextPainter(
        text: TextSpan(text: (from + (to - from) * f).toStringAsFixed(0), style: display(17, color: AppColors.ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset((l + r - label.width) / 2, t + 7));
    }
  }

  @override
  bool shouldRepaint(_StepsPainter old) =>
      old.progress != progress || old.layout.size != layout.size || old.from != from || old.to != to;
}
