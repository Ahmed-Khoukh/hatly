import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/config/theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final Color? fillColor;
  final Color? borderColor;
  final bool hasActiveGlow;
  final bool enableBlur;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 16.0,
    this.blur = 16.0,
    this.fillColor,
    this.borderColor,
    this.hasActiveGlow = false,
    this.enableBlur = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final effectiveFill = fillColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.88));
    final effectiveBorder = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.2)
            : const Color(0x1A0F172A));
    final radius = BorderRadius.circular(borderRadius);

    final shadows = hasActiveGlow
        ? [
            BoxShadow(
              color: primaryColor.withValues(alpha: isDark ? 0.3 : 0.22),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ]
        : (isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F0F172A),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ]);

    final decoration = BoxDecoration(
      color: effectiveFill,
      borderRadius: radius,
      border: Border.all(
        color: effectiveBorder,
        width: 1,
      ),
    );

    final Widget content = onTap != null
        ? Material(
            color: Colors.transparent,
            child: Ink(
              decoration: decoration,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: padding ?? EdgeInsets.zero,
                  child: child,
                ),
              ),
            ),
          )
        : Container(
            padding: padding,
            decoration: decoration,
            child: child,
          );

    if (!enableBlur) {
      return Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: shadows,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: content,
        ),
      ),
    );
  }
}
