import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../viewmodels/memory_viewmodel.dart';
import 'processing_screen.dart';
import 'ai_chat_screen.dart';
import '../widgets/memory_graph.dart';
import '../widgets/memory_score_card.dart';
import '../models/memory_item.dart';
import '../services/api_service.dart';
import '../utils/memory_actions.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  void _showAddBottomSheet(BuildContext parentContext) { MemoryActions.showAddBottomSheet(parentContext); }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      body: Stack(
        children: [
          // ── Background Organic Glow at Top Left ──
          Positioned(
            top: -200,
            left: -150,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 140, sigmaY: 140),
              child: Container(
                width: 500,
                height: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(200),
                  color: AppTheme.neonGreen.withOpacity(dark ? 0.35 : 0.12),
                ),
              ),
            ),
          ),
          // ── Main Content ──
          SafeArea(
            child: Consumer<MemoryViewModel>(
              builder: (context, viewModel, child) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // ═══════════════════════════════════════════
                    //  1. WELCOME HEADER
                    // ═══════════════════════════════════════════
                    Row(
                      children: [
                        // Avatar
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dark ? const Color(0xFF1E1E24) : Colors.black.withOpacity(0.05),
                            border: Border.all(
                              color: AppTheme.neonGreen.withOpacity(0.25),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: Center(
                              child: Icon(
                                Icons.person,
                                color: dark ? Colors.white.withOpacity(0.7) : AppTheme.lightTextSecondary,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Name
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.neonGreen.withOpacity(0.65),
                                ),
                              ),
                              ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  return const LinearGradient(
                                    colors: [
                                      Color(0xFF7A9E24), // Softer, deeper brand secondary
                                      AppTheme.neonGreen, // Core vivid brand color
                                      Colors.white, // Glint/shine
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds);
                                },
                                child: const Text(
                                  'Orhan hy!',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Bell
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dark ? const Color(0xFF1A1A20) : Colors.black.withOpacity(0.05),
                            border: Border.all(
                              color: AppTheme.border(context),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.notifications_outlined,
                              color: dark ? Colors.white.withOpacity(0.65) : AppTheme.lightTextSecondary,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ═══════════════════════════════════════════
                    //  2. MEMORY SCORE CARD
                    // ═══════════════════════════════════════════
                    MemoryScoreCard(items: viewModel.items),

                    const SizedBox(height: 18),

                    // ═══════════════════════════════════════════
                    //  3. SEARCH BAR
                    // ═══════════════════════════════════════════
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: dark ? const Color(0xFF1E1E24) : Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppTheme.border(context),
                        ),
                        boxShadow: dark ? [] : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 18),
                          Expanded(
                            child: Text(
                              'Search memories or ask AI',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: dark ? Colors.white.withOpacity(0.30) : Colors.black.withOpacity(0.35),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _openAIChat(context),
                            child: Container(
                              margin: const EdgeInsets.only(right: 10),
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppTheme.iconBg(context),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  color: dark ? Colors.white.withOpacity(0.45) : Colors.black.withOpacity(0.4),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    //  4. ACTION BUTTONS: Add Memory + Ask AI
                    // ═══════════════════════════════════════════
                    Row(
                      children: [
                        // Add Memory
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showAddBottomSheet(context),
                            child: Container(
                              height: 52,
                              padding: const EdgeInsets.only(left: 6, right: 16),
                              decoration: BoxDecoration(
                                color: AppTheme.neonGreen,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  // Black circle
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF121212),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: AppTheme.neonGreen,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Add Memory',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Ask AI
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _openAIChat(context),
                            child: Container(
                              height: 52,
                              padding: const EdgeInsets.only(left: 6, right: 16),
                              decoration: BoxDecoration(
                                color: dark ? const Color(0xFF18181A) : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: AppTheme.border(context),
                                ),
                                boxShadow: dark ? [] : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  // Darker circle
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.iconBg(context),
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      color: AppTheme.neonGreen,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Ask AI',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.tp(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    // ═══════════════════════════════════════════
                    //  6. RECENT MEMORIES
                    // ═══════════════════════════════════════════
                    Text(
                      'Recent Memories',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.tp(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Real memories
                    if (!viewModel.isLoading)
                      ...List.generate(
                        viewModel.items.length > 3 ? 3 : viewModel.items.length,
                        (index) {
                          final item = viewModel.items[index];
                          final isImageValid = item.imageUrl != null && item.imageUrl!.isNotEmpty;
                          final typeStr = item.url != null ? 'Link' : (item.imageUrl != null ? 'Image' : 'Text');
                          final typeIcon = item.url != null ? Icons.link_rounded : (item.imageUrl != null ? Icons.image_rounded : Icons.text_snippet_rounded);
                          
                          return FadeInItem(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _buildMemoryCard(
                                context,
                                title: item.title,
                                category: item.category,
                                timeAgo: _timeAgo(item.createdAt),
                                typeStr: typeStr,
                                typeIcon: typeIcon,
                                categoryColor: AppTheme.getCategoryColor(item.category),
                                imageUrl: item.imageUrl,
                                onEdit: () {
                                  if (item.url != null) {
                                    MemoryActions.showLinkInputSheet(context, existingItem: item);
                                  } else {
                                    MemoryActions.showTextInputSheet(context, existingItem: item);
                                  }
                                },
                                onDelete: () => viewModel.deleteItem(item.id!),
                              ),
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    //  6. CATEGORY
                    // ═══════════════════════════════════════════
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Category',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.tp(context),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.ts(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 190,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        clipBehavior: Clip.none,
                        children: [
                          _buildCategoryCard(
                            context,
                            name: 'Entertainment',
                            color: const Color(0xFF5B9BF6),
                            subs: [
                              _Sub('Movies', imagePath: 'assets/images/movies.png', hasCircularBackground: true),
                              _Sub('Videos', imagePath: 'assets/images/videos.png'),
                              _Sub('Anime', imagePath: 'assets/images/anime.png', hasCircularBackground: true),
                            ],
                          ),
                          const SizedBox(width: 14),
                          _buildCategoryCard(
                            context,
                            name: 'Ideas',
                            color: AppTheme.neonGreen,
                            subs: [
                              _Sub('Business ideas', icon: Icons.lightbulb_outline_rounded),
                              _Sub('Content', icon: Icons.videocam_outlined),
                            ],
                          ),
                          const SizedBox(width: 14),
                          _buildCategoryCard(
                            context,
                            name: 'Work',
                            color: const Color(0xFFFFAA44),
                            subs: [
                              _Sub('Projects', icon: Icons.work_outline_rounded),
                              _Sub('Tasks', icon: Icons.task_alt_rounded),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ═══════════════════════════════════════════
                    //  7. AI INSIGHT
                    // ═══════════════════════════════════════════
                    const Text(
                      'AI Insight',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => _openAIChat(context),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151518),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Smart Suggestion',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.35),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    viewModel.items.isNotEmpty
                                        ? 'You have ${viewModel.items.length} ideas on ${viewModel.items.first.category.toLowerCase()} saved. Want a summary?'
                                        : 'Start saving memories and I\'ll provide smart suggestions.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white.withOpacity(0.65),
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: AppTheme.neonGreen,
                                    borderRadius: BorderRadius.circular(21),
                                  ),
                                  child: const Text(
                                    'Ask AI',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom padding for navbar
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  ),
);
  }

  // ─── Recent Memory Card ─────────────────────────────────────────

  // ─── Hero Cards ─────────────────────────────────────────────────
  Widget _buildHeroCard1(BuildContext context, MemoryViewModel viewModel) {
    final dark = AppTheme.isDarkMode(context);
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF101B14) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: dark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saved Ideas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.tp(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Weekly idea management',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: Colors.white.withOpacity(0.3), size: 20),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ts(context),
                  ),
                ),
                Text(
                  '52%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.tp(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          // Progress bar
          Row(
            children: [
              Expanded(flex: 52, child: Container(height: 4, decoration: BoxDecoration(color: AppTheme.neonGreen, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(width: 4),
              Expanded(flex: 48, child: Container(height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(2)))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Mock avatars pill
              Container(
                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                 decoration: BoxDecoration(color: AppTheme.neonGreen.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                 child: Text('+${viewModel.items.isEmpty ? 12 : viewModel.items.length}', style: TextStyle(color: AppTheme.neonGreen, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Icon(Icons.calendar_today_rounded, color: Colors.white.withOpacity(0.3), size: 14),
              const SizedBox(width: 6),
              Text(
                'Today',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w500),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildHeroCard2(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF16151E) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: dark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Dashboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.tp(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Instant memory search',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: Colors.white.withOpacity(0.3), size: 20),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text(
                  'Optimization',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ts(context),
                  ),
                ),
                Text(
                  '90%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.tp(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          // Progress bar
          Row(
            children: [
              Expanded(flex: 90, child: Container(height: 4, decoration: BoxDecoration(color: const Color(0xFF9E86FF), borderRadius: BorderRadius.circular(2)))),
              const SizedBox(width: 4),
              Expanded(flex: 10, child: Container(height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(2)))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                 decoration: BoxDecoration(color: const Color(0xFF9E86FF).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                 child: const Text('Active', style: const TextStyle(color: Color(0xFF9E86FF), fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMemoryCard(BuildContext context, {
    required String title,
    required String category,
    required String timeAgo,
    required String typeStr,
    required IconData typeIcon,
    required Color categoryColor,
    String? imageUrl,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    final dark = AppTheme.isDarkMode(context);
    final bool hasImage = imageUrl != null && imageUrl.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF111114) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: dark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.ts(context),
                        ),
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                        child: PopupMenuButton<String>(
                          icon: Icon(Icons.more_horiz_rounded, color: AppTheme.tt(context), size: 18),
                          color: dark ? const Color(0xFF1E1E22) : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.zero,
                          elevation: 8,
                          onSelected: (value) {
                            if (value == 'edit' && onEdit != null) onEdit();
                            if (value == 'delete' && onDelete != null) onDelete();
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_rounded, size: 18, color: AppTheme.tp(context)),
                                  const SizedBox(width: 8),
                                  Text('Edit', style: TextStyle(color: AppTheme.tp(context))),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(Icons.delete_rounded, size: 18, color: Colors.redAccent),
                                  const SizedBox(width: 8),
                                  const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                   ]
                 ),
                 const SizedBox(height: 10),
                 Text(
                   title,
                   style: TextStyle(
                     fontSize: 16,
                     fontWeight: FontWeight.w700,
                     color: AppTheme.tp(context),
                     letterSpacing: -0.2,
                   ),
                 ),
                 const SizedBox(height: 16),
                 Row(
                   children: [
                     Container(
                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                       decoration: BoxDecoration(
                         color: AppTheme.iconBg(context),
                         borderRadius: BorderRadius.circular(12),
                       ),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Icon(typeIcon, color: AppTheme.tt(context), size: 14),
                           const SizedBox(width: 4),
                           Text(
                              typeStr,
                              style: TextStyle(fontSize: 11, color: AppTheme.ts(context), fontWeight: FontWeight.w500)
                           )
                         ]
                       )
                     ),
                     const SizedBox(width: 10),
                     Container(
                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                       decoration: BoxDecoration(
                         color: AppTheme.iconBg(context),
                         borderRadius: BorderRadius.circular(12),
                       ),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Icon(Icons.access_time_rounded, color: AppTheme.tt(context), size: 14),
                           const SizedBox(width: 4),
                           Text(
                              timeAgo,
                              style: TextStyle(fontSize: 11, color: AppTheme.ts(context), fontWeight: FontWeight.w500)
                           )
                         ]
                       )
                     ),
                   ]
                 )
              ]
            ),
          ),
          if (hasImage) ...[
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 85,
                height: 85,
                child: Builder(
                  builder: (context) {
                    String finalUrl = imageUrl!;
                    if (finalUrl.startsWith('/uploads')) {
                      finalUrl = '${ApiService.baseUrl}$finalUrl';
                    }
                    if (finalUrl.contains('localhost')) {
                      finalUrl = finalUrl.replaceAll('localhost', '10.0.2.2');
                    }
                    
                    if (finalUrl.startsWith('http')) {
                      return Image.network(
                        finalUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildBrokenImage(context),
                      );
                    } else {
                      return Image.file(
                        File(finalUrl),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildBrokenImage(context),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ],
      )
    );
  }

  Widget _buildBrokenImage(BuildContext context) {
    return Container(
      color: AppTheme.iconBg(context),
      child: Icon(Icons.broken_image_rounded, color: AppTheme.ts(context), size: 20),
    );
  }

  // ─── Category Card ──────────────────────────────────────────────
  Widget _buildCategoryCard(BuildContext context, {
    required String name,
    required Color color,
    required List<_Sub> subs,
  }) {
    final dark = AppTheme.isDarkMode(context);
    return Container(
      width: 270,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF151518) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: dark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub icons row — Scrollable to prevent overflow
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: subs.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Column(
                    children: [
                      if (s.imagePath != null)
                        Container(
                          width: 56,
                          height: 56,
                          decoration: s.hasCircularBackground
                              ? BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.iconBg(context),
                                )
                              : null,
                          child: Center(
                            child: Image.asset(
                              s.imagePath!,
                              width: s.hasCircularBackground ? 36 : 50,
                              height: s.hasCircularBackground ? 36 : 50,
                              fit: BoxFit.contain,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withOpacity(0.08),
                          ),
                          child: Icon(s.icon, color: color, size: 28),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ts(context),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const Spacer(),
          Text(
            name,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.tp(context),
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────
  String _timeAgo(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final aDate = DateTime(dt.year, dt.month, dt.day);
    
    final diffDays = today.difference(aDate).inDays;
    
    if (diffDays == 0) {
      return 'Today';
    } else if (diffDays == 1) {
      return 'Yesterday';
    } else if (diffDays < 7) {
      return '$diffDays days ago';
    } else {
      return DateFormat('MMM d, yyyy').format(dt);
    }
  }

    void _openAIChat(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AIChatScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.08),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
          final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOut),
          );
          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      ),
    );
  }

  IconData _catIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Icons.work_outline_rounded;
      case 'recipe':
        return Icons.restaurant_menu_rounded;
      case 'idea':
      case 'ideas':
        return Icons.lightbulb_outline_rounded;
      case 'travel':
        return Icons.flight_takeoff_rounded;
      case 'receipt':
      case 'receipts':
        return Icons.receipt_long_rounded;
      case 'link':
        return Icons.link_rounded;
      case 'note':
      case 'notes':
        return Icons.note_outlined;
      default:
        return Icons.folder_outlined;
    }
  }
}

// ─── Data Class ────────────────────────────────────────────────────
class _Sub {
  final String label;
  final IconData? icon;
  final String? imagePath;
  final bool hasCircularBackground;
  
  _Sub(this.label, {this.icon, this.imagePath, this.hasCircularBackground = false});
}
