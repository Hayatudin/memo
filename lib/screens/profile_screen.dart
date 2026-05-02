import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../widgets/glass_card.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/animations.dart';
import 'appearance_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      body: SafeArea(
        child: Consumer<MemoryViewModel>(
          builder: (context, viewModel, child) {
            return ListView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const SizedBox(height: 10),
                Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: AppTheme.tp(context),
                  ),
                ),
                const SizedBox(height: 28),

                // Avatar section
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.neonGreen.withOpacity(0.6),
                              AppTheme.neonGreen.withOpacity(0.2),
                            ],
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: AppTheme.card(context),
                          child: Icon(Icons.person_rounded, size: 44,
                              color: AppTheme.neonGreen.withOpacity(0.7)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'John Doe',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.tp(context),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'john.doe@memoryai.com',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.ts(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Stats row
                FadeInItem(
                  index: 0,
                  child: GlassCard(
                    borderRadius: 20,
                    blur: 20,
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(context, '${viewModel.items.length}', 'Memories'),
                        Container(height: 36, width: 1, color: AppTheme.border(context)),
                        _buildStatItem(
                          context,
                          '${viewModel.items.map((e) => e.category).toSet().length}',
                          'Categories',
                        ),
                        Container(height: 36, width: 1, color: AppTheme.border(context)),
                        _buildStatItem(
                          context,
                          '${viewModel.items.where((e) => e.imageUrl != null && e.imageUrl!.isNotEmpty).length}',
                          'Images',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Account section
                FadeInItem(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          'ACCOUNT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.tt(context),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _buildListTile(Icons.person_outline_rounded, 'Personal Information'),
                            _divider(context),
                            _buildListTile(Icons.security_rounded, 'Security & Privacy'),
                            _divider(context),
                            _buildListTile(Icons.cloud_outlined, 'Storage & Backup'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Settings section
                FadeInItem(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          'SETTINGS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.tt(context),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _buildListTile(Icons.notifications_outlined, 'Notifications'),
                            _divider(context),
                            _buildListTile(
                              Icons.dark_mode_outlined,
                              'Appearance',
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(milliseconds: 350),
                                    reverseTransitionDuration: const Duration(milliseconds: 300),
                                    pageBuilder: (context, animation, secondaryAnimation) =>
                                        const AppearanceScreen(),
                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0.0, 0.05),
                                            end: Offset.zero,
                                          ).animate(CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutCubic,
                                          )),
                                          child: child,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                            _divider(context),
                            _buildListTile(Icons.help_outline_rounded, 'Help & Support'),
                            _divider(context),
                            _buildListTile(Icons.info_outline_rounded, 'About'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Version
                Center(
                  child: Text(
                    'Memory AI v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.tt(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 120),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.neonGreen,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTheme.ts(context),
          ),
        ),
      ],
    );
  }

  Widget _divider(BuildContext context) {
    return Divider(height: 0, indent: 56, color: AppTheme.border(context));
  }

  Widget _buildListTile(IconData icon, String title, {VoidCallback? onTap}) {
    return Builder(
      builder: (context) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.iconBg(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.ts(context), size: 20),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppTheme.tp(context),
            ),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: AppTheme.tt(context), size: 22),
          onTap: onTap ?? () {
            HapticFeedback.lightImpact();
          },
        );
      },
    );
  }
}
