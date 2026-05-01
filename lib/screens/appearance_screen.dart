import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../viewmodels/theme_viewmodel.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVM = context.watch<ThemeViewModel>();
    final isDark = themeVM.isDark;

    // Adaptive colors
    final bgColor = isDark ? const Color(0xFF0A0A0F) : AppTheme.lightBg;
    final cardColor = isDark ? const Color(0xFF141418) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.06)
        : Colors.black.withOpacity(0.06);
    final textPrimary = isDark ? Colors.white : AppTheme.lightTextPrimary;
    final textSecondary = isDark
        ? Colors.white.withOpacity(0.45)
        : AppTheme.lightTextSecondary;
    final iconBgColor = isDark
        ? Colors.white.withOpacity(0.06)
        : Colors.black.withOpacity(0.05);

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // ═══ APP BAR ═══
          SliverAppBar(
            backgroundColor: bgColor,
            surfaceTintColor: Colors.transparent,
            pinned: true,
            expandedHeight: 120,
            leading: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1C1C1E)
                        : Colors.black.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded,
                      color: textPrimary, size: 16),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),

          // ═══ THEME SECTION ═══
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text(
                'THEME',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),

          // ═══ THEME CARDS ═══
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    // Dark Mode
                    _buildThemeOption(
                      context: context,
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark',
                      subtitle: 'Easy on the eyes',
                      isSelected: themeVM.themeMode == ThemeMode.dark,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        themeVM.setThemeMode(ThemeMode.dark);
                      },
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      iconBgColor: iconBgColor,
                    ),
                    Divider(
                        height: 0,
                        indent: 64,
                        color: borderColor),
                    // Light Mode
                    _buildThemeOption(
                      context: context,
                      icon: Icons.light_mode_rounded,
                      title: 'Light',
                      subtitle: 'Classic bright look',
                      isSelected: themeVM.themeMode == ThemeMode.light,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        themeVM.setThemeMode(ThemeMode.light);
                      },
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      iconBgColor: iconBgColor,
                    ),
                  ],
                ),
              ),
            ),
          ),


          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color iconBgColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.neonGreen.withOpacity(0.15)
                    : iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon,
                  color: isSelected ? AppTheme.neonGreen : textSecondary,
                  size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppTheme.neonGreen
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.neonGreen
                      : textSecondary.withOpacity(0.4),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      color: Colors.black, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
