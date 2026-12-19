import 'dart:ui';
import 'package:flutter/material.dart';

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
    final effectiveFill = fillColor ?? Colors.white.withValues(alpha: 0.08);
    final effectiveBorder = borderColor ?? Colors.white.withValues(alpha: 0.2);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      color: effectiveFill,
      borderRadius: radius,
      border: Border.all(
        color: effectiveBorder,
        width: 1,
      ),
      boxShadow: hasActiveGlow
          ? [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.3),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ]
          : null,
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
        child: ClipRRect(
          borderRadius: radius,
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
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
