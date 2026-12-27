import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Premium custom card widget with adaptive Light/Dark surface, hairline border,
/// and optional accent glow or interactivity.
class P70Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool hasAccentGlow;
  final Color? borderColor;
  final Color? backgroundColor;
  final double? width;
  final double? height;

  const P70Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.hasAccentGlow = false,
    this.borderColor,
    this.backgroundColor,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBorder = AppColors.getBorder(context);
    final defaultSurface = AppColors.getSurface(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final border = BorderSide(
      color: borderColor ?? (hasAccentGlow ? AppColors.accent : defaultBorder),
      width: hasAccentGlow ? 1.5 : 1.0,
    );

    final decoration = BoxDecoration(
      color: backgroundColor ?? defaultSurface,
      borderRadius: BorderRadius.circular(26),
      border: Border.fromBorderSide(border),
      boxShadow: hasAccentGlow
          ? [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.12),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ]
          : [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.25) : Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
    );

    Widget content = Container(
      width: width,
      height: height,
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          overlayColor: WidgetStateProperty.all(AppColors.accentMuted),
          child: content,
        ),
      );
    }

    return content;
  }
}
