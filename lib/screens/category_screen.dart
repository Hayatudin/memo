import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../widgets/animations.dart';
import 'category_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  static const List<_CategoryData> _defaultCategories = [
    _CategoryData('Entertainment', Icons.video_library_rounded, AppTheme.neonGreen),
    _CategoryData('Ideas', Icons.lightbulb_rounded, AppTheme.neonGreen),
    _CategoryData('Music', Icons.music_note_rounded, AppTheme.neonGreen),
    _CategoryData('Tech', Icons.hub_rounded, AppTheme.neonGreen),
    _CategoryData('Books', Icons.auto_stories_rounded, AppTheme.neonGreen),
    _CategoryData('Resources', Icons.link_rounded, AppTheme.neonGreen),
  ];

  final List<_CategoryData> _customCategories = [];

  void _showAddCategorySheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.isDarkMode(context) ? const Color(0xFF141418) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.tt(context).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'New Category',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.tp(context),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 20),
                // Title field
                TextField(
                  controller: titleController,
                  style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(
                      color: AppTheme.ts(context),
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: AppTheme.iconBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppTheme.border(context),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.neonGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Description field
                TextField(
                  controller: descController,
                  style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 3,
                  minLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Description (optional)',
                    labelStyle: TextStyle(
                      color: AppTheme.ts(context),
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: AppTheme.iconBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppTheme.border(context),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.neonGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Create button
                GestureDetector(
                  onTap: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    HapticFeedback.lightImpact();
                    setState(() {
                      _customCategories.add(
                        _CategoryData(
                          title,
                          Icons.folder_rounded,
                          AppTheme.neonGreen,
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.neonGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        'Create',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = [..._defaultCategories, ..._customCategories];

    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      body: SafeArea(
        child: Consumer<MemoryViewModel>(
          builder: (context, viewModel, child) {
            final categoryCounts = <String, int>{};
            for (final item in viewModel.items) {
              categoryCounts[item.category] =
                  (categoryCounts[item.category] ?? 0) + 1;
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // ═══ HEADER ═══
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.tp(context),
                            letterSpacing: -0.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _showAddCategorySheet();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppTheme.border(context),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add,
                                  color: AppTheme.ts(context),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Add Category',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.ts(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ═══ CATEGORY GRID ═══
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.88,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final cat = allCategories[index];
                        final count = categoryCounts[cat.label] ?? 0;
                        final isCustom = index >= _defaultCategories.length;
                        return FadeInItem(
                          index: index,
                          child: _buildCategoryCard(cat, count, isCustom: isCustom),
                        );
                      },
                      childCount: allCategories.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryCard(_CategoryData cat, int count, {bool isCustom = false}) {
    const double notchRadius = 50.0;
    const double cornerRadius = 20.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryDetailScreen(
              categoryName: cat.label,
              categoryIcon: cat.icon,
              categoryColor: cat.color,
            ),
          ),
        );
      },
      child: SizedBox.expand(
        child: Stack(
          children: [
            // ── Notched card body ──
            Positioned.fill(
              child: ClipPath(
                clipper: _NotchedCardClipper(
                  notchRadius: notchRadius,
                  cornerRadius: cornerRadius,
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.isDarkMode(context) ? const Color(0xFF141418) : Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Top row: Icon + optional 3-dot menu ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Layered Icon ──
                          SizedBox(
                            width: 58,
                            height: 58,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: cat.color,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                      child: Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: cat.color.withOpacity(0.6),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.15),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Icon(
                                            cat.icon,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // ── Three-dot menu for custom categories ──
                          if (isCustom)
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert_rounded,
                                color: Colors.white.withOpacity(0.5),
                                size: 20,
                              ),
                              color: const Color(0xFF1C1C1E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_rounded,
                                          color: Colors.white.withOpacity(0.7), size: 18),
                                      const SizedBox(width: 10),
                                      const Text('Edit',
                                          style: TextStyle(color: Colors.white, fontSize: 14)),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          color: Colors.redAccent.withOpacity(0.8), size: 18),
                                      const SizedBox(width: 10),
                                      Text('Delete',
                                          style: TextStyle(
                                              color: Colors.redAccent.withOpacity(0.8),
                                              fontSize: 14)),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showEditCategorySheet(cat);
                                } else if (value == 'delete') {
                                  _confirmDeleteCategory(cat);
                                }
                              },
                            ),
                        ],
                      ),
                      const Spacer(),
                      // ── Name ──
                      Text(
                        cat.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.tp(context),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // ── Count ──
                      Text(
                        '$count Items',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ts(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // ── Arrow in cutout ──
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryDetailScreen(
                        categoryName: cat.label,
                        categoryIcon: cat.icon,
                        categoryColor: cat.color,
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  width: notchRadius,
                  height: notchRadius,
                  child: Center(
                    child: Icon(
                      Icons.arrow_outward_rounded,
                      color: AppTheme.ts(context),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditCategorySheet(_CategoryData cat) {
    final titleController = TextEditingController(text: cat.label);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF141418),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text(
                  'Edit Category',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.neonGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () {
                    final newTitle = titleController.text.trim();
                    if (newTitle.isEmpty) return;
                    HapticFeedback.lightImpact();
                    setState(() {
                      final idx = _customCategories.indexOf(cat);
                      if (idx != -1) {
                        _customCategories[idx] = _CategoryData(
                          newTitle,
                          cat.icon,
                          cat.color,
                        );
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.neonGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteCategory(_CategoryData cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Delete Category?',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${cat.label}"?',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              setState(() {
                _customCategories.remove(cat);
              });
              Navigator.pop(ctx);
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Custom Clipper: Rounded rect with concave notch at bottom-right ──
class _NotchedCardClipper extends CustomClipper<Path> {
  final double notchRadius;
  final double cornerRadius;

  const _NotchedCardClipper({
    required this.notchRadius,
    required this.cornerRadius,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    final r = cornerRadius;
    final n = notchRadius;

    path.moveTo(r, 0);

    // Top edge → top-right corner
    path.lineTo(w - r, 0);
    path.arcToPoint(Offset(w, r),
        radius: Radius.circular(r), clockwise: true);

    // Right edge → down to notch start
    path.lineTo(w, h - n - r);

    // Small rounding before the concave notch
    path.arcToPoint(Offset(w - r, h - n),
        radius: Radius.circular(r), clockwise: true);

    // Concave arc (the notch cutout)
    path.arcToPoint(Offset(w - n, h - r),
        radius: Radius.circular(n - r), clockwise: false);

    // Small rounding after the notch into bottom edge
    path.arcToPoint(Offset(w - n - r, h),
        radius: Radius.circular(r), clockwise: true);

    // Bottom edge → bottom-left corner
    path.lineTo(r, h);
    path.arcToPoint(Offset(0, h - r),
        radius: Radius.circular(r), clockwise: true);

    // Left edge → top-left corner
    path.lineTo(0, r);
    path.arcToPoint(Offset(r, 0),
        radius: Radius.circular(r), clockwise: true);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _NotchedCardClipper oldClipper) {
    return oldClipper.notchRadius != notchRadius ||
        oldClipper.cornerRadius != cornerRadius;
  }
}

class _CategoryData {
  final String label;
  final IconData icon;
  final Color color;

  const _CategoryData(this.label, this.icon, this.color);
}
