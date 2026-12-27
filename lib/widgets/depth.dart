import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Building blocks for the app's chunky 3D look. All motion is skipped when
/// the system asks for reduced animations.

bool reduceMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Leans towards the finger while touched, then springs back.
class TiltCard extends StatefulWidget {
  final Widget child;
  final double maxTilt;

  const TiltCard({super.key, required this.child, this.maxTilt = 0.12});

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _tilt = Offset.zero;

  void _lean(PointerEvent e) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() {
      _tilt = Offset(
        (e.localPosition.dx / size.width - 0.5).clamp(-0.5, 0.5) * 2,
        (e.localPosition.dy / size.height - 0.5).clamp(-0.5, 0.5) * 2,
      );
    });
  }

  void _rest(PointerEvent _) => setState(() => _tilt = Offset.zero);

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.child;
    return Listener(
      onPointerDown: _lean,
      onPointerMove: _lean,
      onPointerUp: _rest,
      onPointerCancel: _rest,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(begin: Offset.zero, end: _tilt),
        duration: Duration(milliseconds: _tilt == Offset.zero ? 650 : 140),
        curve: _tilt == Offset.zero ? Curves.elasticOut : Curves.easeOut,
        builder: (context, t, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(-t.dy * widget.maxTilt)
            ..rotateY(t.dx * widget.maxTilt),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Tips a panel up into place, one after another down the page.
class Entrance extends StatelessWidget {
  final int index;
  final Widget child;

  const Entrance({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final start = (index * 0.11).clamp(0.0, 0.5);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 950),
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..translateByDouble(0, (1 - t) * 60, 0, 1)
            ..rotateX((1 - t) * -0.6),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A number that rolls to its new value.
class CountUp extends StatelessWidget {
  final double value;
  final int decimals;
  final String suffix;
  final TextStyle style;

  const CountUp(this.value, {super.key, this.decimals = 0, this.suffix = '', required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: Duration(milliseconds: reduceMotion(context) ? 0 : 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text('${v.toStringAsFixed(decimals)}$suffix', style: style),
    );
  }
}

/// A solid slab with a visible side. It sinks when pressed or while [down].
class Slab extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color side;
  final double depth;
  final double radius;
  final bool down;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const Slab({
    super.key,
    required this.child,
    required this.color,
    required this.side,
    this.depth = 6,
    this.radius = 20,
    this.down = false,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  State<Slab> createState() => _SlabState();
}

class _SlabState extends State<Slab> {
  bool _pressed = false;

  void _set(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final sunk = _pressed ? widget.depth : (widget.down ? widget.depth * 0.7 : 0.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: widget.onTap == null ? null : () => _set(false),
      child: DecoratedBox(
        decoration: BoxDecoration(color: widget.side, borderRadius: BorderRadius.circular(widget.radius)),
        child: AnimatedContainer(
          duration: Duration(milliseconds: reduceMotion(context) ? 0 : 160),
          curve: Curves.easeOutBack,
          // The top face slides down over the side; the outer size never changes.
          transform: Matrix4.translationValues(0, sunk, 0),
          margin: EdgeInsets.only(bottom: widget.depth),
          padding: widget.padding,
          decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(widget.radius)),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The segmented gauge from the logo, red at zero and green at 100.
class ScoreGauge extends StatelessWidget {
  final double value; // 0..1
  final Color track;
  final Widget child;

  const ScoreGauge({super.key, required this.value, required this.track, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: Duration(milliseconds: reduceMotion(context) ? 0 : 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => CustomPaint(painter: _GaugePainter(v, track), child: child),
      child: Center(child: child),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final Color track;

  _GaugePainter(this.value, this.track);

  static const _segments = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final w = r * 0.095;
    canvas.translate(size.width / 2, size.height / 2 + r * 0.06);
    for (var i = 0; i < _segments; i++) {
      final f = i / (_segments - 1);
      final lit = value > 0 && f <= value + 0.001;
      final color = lit ? AppColors.gauge(f) : track;
      canvas.save();
      canvas.rotate((-135 + 270 * f) * math.pi / 180);
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2, -r, w, r * 0.27), Radius.circular(w / 2));
      canvas.drawRRect(rect, Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.track != track;
}

/// Paper confetti that tumbles over [child] each time [burst] turns true.
class Celebration extends StatefulWidget {
  final bool burst;
  final Widget child;

  const Celebration({super.key, required this.burst, required this.child});

  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didUpdateWidget(Celebration old) {
    super.didUpdateWidget(old);
    if (widget.burst && !old.burst && !reduceMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _ConfettiPainter(_c)))),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> t;

  _ConfettiPainter(this.t) : super(repaint: t);

  static const _colors = [
    AppColors.red, AppColors.yellow, AppColors.green, AppColors.blue, AppColors.violet, AppColors.cream,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value == 0 || t.value == 1) return;
    final rnd = math.Random(70);
    final time = t.value * 2.6;
    for (var i = 0; i < 110; i++) {
      final angle = -math.pi / 2 + (rnd.nextDouble() - 0.5) * 1.9;
      final speed = size.height * (0.5 + rnd.nextDouble() * 0.75);
      final spin = 3 + rnd.nextDouble() * 9;
      final s = 6 + rnd.nextDouble() * 9;
      final x = size.width / 2 + math.cos(angle) * speed * time * 0.55;
      final y = size.height * 0.45 + math.sin(angle) * speed * time * 0.8 + size.height * 0.62 * time * time * 0.7;
      final flip = math.cos(time * spin + i);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(time * spin * 0.4 + i);
      canvas.scale(1, flip.abs() * 0.9 + 0.1);
      final base = _colors[i % _colors.length];
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s, height: s * 1.4),
        Paint()
          ..color = (flip > 0 ? base : Color.lerp(base, Colors.black, 0.25)!)
              .withValues(alpha: ((1 - t.value) * 3).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
