import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  final bool useSafeArea;

  const BackgroundWrapper({
    super.key,
    required this.child,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.5, 1.0],
          colors: [
            AppTheme.darkBg,
            Color(0xFF0D0D15),
            AppTheme.darkSurface,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Top-left decorative neon glow
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.neonGreen.withOpacity(0.06),
                    AppTheme.neonGreen.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // Bottom-right decorative glow
          Positioned(
            bottom: 80,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF1A8A6A).withOpacity(0.06),
                    const Color(0xFF1A8A6A).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // Subtle center glow
          Positioned(
            top: MediaQuery.of(context).size.height * 0.35,
            left: MediaQuery.of(context).size.width * 0.2,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3B4FFF).withOpacity(0.04),
                    const Color(0xFF3B4FFF).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // The actual content
          useSafeArea ? SafeArea(child: child) : child,
        ],
      ),
    );
  }
}
