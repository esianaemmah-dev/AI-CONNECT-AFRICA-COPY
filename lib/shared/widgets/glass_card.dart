import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.gradient,
    this.borderColor,
    this.borderRadius = 20,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderRadius;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final isDark = ac.isDark;

    final decoration = BoxDecoration(
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.darkTheme.surface.withValues(alpha: 0.92),
                    AppColors.darkTheme.surface.withValues(alpha: 0.78),
                  ]
                : const [
                    Color(0xFFFFFFFF),
                    Color(0xFFF3F7FF),
                  ],
          ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ??
            (isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.92)),
        width: 1.2,
      ),
      boxShadow: ac.softShadow(isDark),
    );

    final container = Container(
      decoration: decoration,
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      );
    }
    return container;
  }
}

class GradientGlassCard extends StatelessWidget {
  const GradientGlassCard({
    super.key,
    required this.child,
    required this.color,
    this.borderRadius = 20,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final double borderRadius;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final decoration = ac.sculptedSurface(
      radius: borderRadius,
      tint: color,
      elevated: true,
    );

    final container = Container(
      decoration: decoration,
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      );
    }
    return container;
  }
}
