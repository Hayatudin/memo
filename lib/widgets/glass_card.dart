import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double opacity;
  final VoidCallback? onTap;
  final bool glowEffect;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.padding,
    this.blur = 15.0,
    this.opacity = 0.06,
    this.onTap,
    this.glowEffect = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    
    Widget card = Container(
      decoration: BoxDecoration(
        boxShadow: glowEffect
            ? AppTheme.subtleGlow(opacity: 0.1)
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(dark ? 0.2 : 0.06),
                  blurRadius: dark ? 24 : 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: dark ? blur : 0,
            sigmaY: dark ? blur : 0,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withOpacity(opacity)
                  : Colors.white,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: dark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.06),
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }
}
