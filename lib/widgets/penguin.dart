import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/companion.dart';
import '../core/theme.dart';
import 'depth.dart';

/// The companion. Breathes, blinks, and shows how things are going.
class Penguin extends StatefulWidget {
  final Mood mood;
  final double size;

  const Penguin(this.mood, {super.key, this.size = 96});

  @override
  State<Penguin> createState() => _PenguinState();
}

class _PenguinState extends State<Penguin> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduceMotion(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(child: CustomPaint(size: Size(widget.size, widget.size * 1.12), painter: _PenguinPainter(widget.mood, _c))),
      );
}

class _PenguinPainter extends CustomPainter {
  final Mood mood;
  final Animation<double> t;

  _PenguinPainter(this.mood, this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final wave = math.sin(t.value * 2 * math.pi);
    final cheer = mood == Mood.cheering;
    final sleepy = mood == Mood.sleepy;
    final fill = Paint()..isAntiAlias = true;
    void oval(double x, double y, double w, double h, Color c) => canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), fill..color = c);

    oval(50, 108, 62, 7, const Color(0x33000000));
    canvas.save();
    if (cheer) canvas.translate(0, -5 * wave.abs());
    oval(37, 105, 24, 10, const Color(0xFFFF9A2E));
    oval(63, 105, 24, 10, const Color(0xFFFF9A2E));

    // Leaning side to side, like walking.
    canvas.translate(50, 104);
    canvas.rotate(wave * (cheer ? 0.07 : sleepy ? 0.015 : 0.035));
    canvas.translate(-50, -104);

    void wing(double side) {
      canvas.save();
      canvas.translate(50 + side * 33, 56);
      canvas.rotate(side * (cheer ? -2.3 + wave * 0.25 : -0.35 - (mood == Mood.happy ? wave.abs() * 0.18 : 0)));
      canvas.drawOval(const Rect.fromLTWH(-7, -4, 14, 40), fill..color = const Color(0xFF223A63));
      canvas.restore();
    }

    wing(-1);
    wing(1);
    final breath = 1 + wave * 0.012;
    final shape = RRect.fromRectAndRadius(const Rect.fromLTRB(17, 8, 83, 105), const Radius.elliptical(33, 42));
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRRect(shape, fill..color = const Color(0xFF34588F));
    canvas.drawRRect(shape.shift(const Offset(7, 0)), fill..color = const Color(0xFF2B4A7F));
    canvas.restore();
    oval(50, 77, 50 * breath, 50, AppColors.cream);
    oval(37, 41, 28, 30, AppColors.cream);
    oval(63, 41, 28, 30, AppColors.cream);

    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2;
    final blink = !sleepy && !cheer && t.value > 0.93;
    for (final side in [-1.0, 1.0]) {
      final x = 50 + side * 12;
      if (sleepy || blink) {
        canvas.drawArc(Rect.fromCenter(center: Offset(x, 40), width: 11, height: 7), 0.2, math.pi - 0.4, false, line);
      } else if (cheer) {
        canvas.drawArc(Rect.fromCenter(center: Offset(x, 43), width: 11, height: 10), math.pi + 0.2, math.pi - 0.4, false, line);
      } else {
        oval(x, 41, 9, 11, AppColors.ink);
        oval(x + 1.8, 38.5, 3.2, 3.8, Colors.white);
      }
      if (mood == Mood.worried) canvas.drawLine(Offset(x - 6, 31.5 - side * 2.5), Offset(x + 6, 31.5 + side * 2.5), line);
    }
    oval(26, 52, 9, 5, const Color(0x66FF6F52));
    oval(74, 52, 9, 5, const Color(0x66FF6F52));
    final beak = Path()
      ..moveTo(41, 49)
      ..quadraticBezierTo(50, 44, 59, 49)
      ..quadraticBezierTo(50, cheer ? 66 : 60, 41, 49);
    canvas.drawPath(beak, fill..color = const Color(0xFFFF9A2E));

    if (mood == Mood.ready || cheer) {
      // The headband, with its two ends behind the head.
      canvas.drawPath(Path()..addPolygon([const Offset(74, 20), const Offset(93, 12), const Offset(90, 20), const Offset(95, 27)], true), fill..color = const Color(0xFFD9553B));
      canvas.save();
      canvas.clipRRect(shape);
      canvas.drawRect(const Rect.fromLTRB(10, 17, 90, 25), fill..color = AppColors.red);
      canvas.restore();
    }
    canvas.restore();
    if (sleepy) {
      for (final (x, y, s) in [(80.0, 22.0, 15.0), (90.0, 10.0, 11.0)]) {
        final z = TextPainter(text: TextSpan(text: 'z', style: display(s, color: AppColors.blue)), textDirection: TextDirection.ltr)..layout();
        z.paint(canvas, Offset(x, y - 4 + wave * 2));
      }
    }
  }

  @override
  bool shouldRepaint(_PenguinPainter old) => old.mood != mood;
}
