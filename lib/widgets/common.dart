import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import 'depth.dart';

/// A coloured 3D panel.
class Panel extends StatelessWidget {
  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  const Panel({super.key, required this.color, required this.child, this.onTap, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) => TiltCard(
        maxTilt: onTap == null ? 0.05 : 0.1,
        child: SizedBox(
          width: double.infinity,
          child: Slab(color: color, side: AppColors.side(color), radius: 30, depth: 7, padding: padding, onTap: onTap, child: child),
        ),
      );
}

/// A flat card in the colour of the theme.
class Tile extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const Tile({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: SizedBox(width: double.infinity, child: child)),
      );
}

class SolidButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;

  const SolidButton(this.label, {super.key, this.icon, required this.onTap, this.color = AppColors.yellow, this.textColor = AppColors.ink});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: Slab(
            color: color,
            side: AppColors.side(color),
            radius: 18,
            depth: 5,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: onTap == null
                ? null
                : () {
                    Haptics.tap();
                    onTap!();
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 19, color: textColor), const SizedBox(width: 9)],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: display(17, color: textColor))),
              ],
            ),
          ),
        ),
      );
}

/// Round minus and plus around a value.
class Stepper3D extends StatelessWidget {
  final String label;
  final Widget value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const Stepper3D({super.key, required this.label, required this.value, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String action, VoidCallback? onTap) => Semantics(
          button: true,
          label: '$action $label',
          child: SizedBox(
            width: 48,
            height: 50,
            child: Slab(
              color: onTap == null ? Theme.of(context).colorScheme.outlineVariant : AppColors.yellow,
              side: onTap == null ? Theme.of(context).colorScheme.outlineVariant : AppColors.side(AppColors.yellow),
              radius: 15,
              depth: 4,
              padding: EdgeInsets.zero,
              onTap: onTap == null
                  ? null
                  : () {
                      Haptics.tick();
                      onTap();
                    },
              child: Center(child: Icon(icon, size: 21, color: AppColors.ink)),
            ),
          ),
        );
    return Row(
      children: [
        button(LucideIcons.minus, 'Less', onMinus),
        Expanded(child: Center(child: value)),
        button(LucideIcons.plus, 'More', onPlus),
      ],
    );
  }
}

/// A tick-off block for one habit.
class HabitTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool done;
  final VoidCallback onTap;

  const HabitTile({super.key, required this.label, required this.icon, required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = done ? AppColors.ink : Colors.white;
    void tap() {
      Haptics.tick();
      onTap();
    }

    return Semantics(
      button: true,
      toggled: done,
      label: label,
      excludeSemantics: true,
      onTap: tap,
      child: Slab(
        color: done ? AppColors.cream : const Color(0xFF1764C4),
        side: const Color(0xFF0F4C9A),
        down: !done,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        onTap: tap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            AnimatedSwitcher(
              duration: Duration(milliseconds: reduceMotion(context) ? 0 : 260),
              transitionBuilder: (child, a) => RotationTransition(
                turns: Tween(begin: 0.7, end: 1.0).animate(a),
                child: ScaleTransition(scale: a, child: child),
              ),
              child: Icon(done ? LucideIcons.circleCheckBig : icon, key: ValueKey(done), size: 24, color: done ? const Color(0xFF0F8F63) : fg),
            ),
            Flexible(
              child: Text(label, maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: body(label.length > 16 ? 13 : 14, weight: FontWeight.w600, color: fg).copyWith(height: 1.1)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Equal columns without a nested scroll view.
class TileGrid extends StatelessWidget {
  final List<Widget> children;
  final int columns;
  final double height;

  const TileGrid({super.key, required this.children, this.columns = 3, this.height = 98});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var row = 0; row < children.length; row += columns)
            Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
              child: SizedBox(
                height: height * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + columns; i++) ...[
                      if (i > row) const SizedBox(width: 10),
                      Expanded(child: i < children.length ? children[i] : const SizedBox()),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
}

/// Shows the value of an async provider, with shared loading and error states.
class Loading extends StatelessWidget {
  final Object? error;

  const Loading({super.key, this.error});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : Padding(padding: const EdgeInsets.all(28), child: Text('Your data could not be opened.\n\n$error', textAlign: TextAlign.center)),
        ),
      );
}

void showNote(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
