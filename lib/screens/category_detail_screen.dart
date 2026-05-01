import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final IconData categoryIcon;
  final Color categoryColor;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Mutable items list
  late final List<_SampleItem> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      _SampleItem(
        'Meeting Notes',
        'Discussion about Q2 roadmap and sprint planning for the upcoming release.',
        'Today, 2:30 PM',
        'text',
      ),
      _SampleItem(
        'Project Ideas',
        'AI-powered memory assistant app with voice input and smart categorization.',
        'Yesterday',
        'text',
      ),
      _SampleItem(
        'Research Links',
        'Flutter custom paint techniques and advanced animation patterns.',
        '2 days ago',
        'link',
      ),
      _SampleItem(
        'Quick Note',
        'Remember to check the design system color tokens before the review.',
        '3 days ago',
        'text',
      ),
      _SampleItem(
        'Bookmark',
        'Interesting article about neural networks and their applications in mobile apps.',
        'Last week',
        'link',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_SampleItem> get _filteredItems {
    if (_searchQuery.isEmpty) return _items;
    final q = _searchQuery.toLowerCase();
    return _items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'link':
        return Icons.link_rounded;
      case 'image':
        return Icons.image_rounded;
      default:
        return Icons.text_fields_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      backgroundColor: dark ? Colors.black : AppTheme.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // ═══ APP BAR ═══
          SliverAppBar(
            backgroundColor: dark ? Colors.black : AppTheme.lightBg,
            surfaceTintColor: Colors.transparent,
            pinned: true,
            expandedHeight: 180,
            leading: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                if (_isSearching) {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchController.clear();
                  });
                } else {
                  Navigator.pop(context);
                }
              },
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xFF1C1C1E) : Colors.black.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppTheme.tp(context), size: 16),
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: _isSearching
                        ? widget.categoryColor.withOpacity(0.2)
                        : (dark ? const Color(0xFF1C1C1E) : Colors.black.withOpacity(0.05)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isSearching ? Icons.close_rounded : Icons.search_rounded,
                    color: _isSearching ? widget.categoryColor : AppTheme.tp(context),
                    size: 18,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                widget.categoryName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.tp(context),
                  letterSpacing: -0.5,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      widget.categoryColor.withOpacity(0.15),
                      dark ? Colors.black : AppTheme.lightBg,
                    ],
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60, right: 30),
                    child: Icon(
                      widget.categoryIcon,
                      size: 80,
                      color: widget.categoryColor.withOpacity(0.08),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ═══ SEARCH BAR ═══
          if (_isSearching)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search in ${widget.categoryName}...',
                    hintStyle: TextStyle(
                      color: AppTheme.tt(context),
                      fontSize: 15,
                    ),
                    filled: true,
                    fillColor: dark ? const Color(0xFF1C1C1E) : Colors.white,
                    prefixIcon: Icon(Icons.search_rounded,
                        color: AppTheme.tt(context), size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: widget.categoryColor.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

          // ═══ ITEM COUNT ═══
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Text(
                _isSearching && _searchQuery.isNotEmpty
                    ? '${items.length} result${items.length != 1 ? 's' : ''} found'
                    : '${items.length} Items',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ts(context),
                ),
              ),
            ),
          ),

          // ═══ EMPTY STATE ═══
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isSearching
                          ? Icons.search_off_rounded
                          : Icons.inbox_rounded,
                      size: 48,
                      color: AppTheme.tt(context),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isSearching ? 'No results found' : 'No items yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.ts(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ═══ ITEMS LIST ═══
          if (items.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    return _buildItemCard(item, index);
                  },
                  childCount: items.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ═══ FAB ═══
      floatingActionButton: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          _showAddItemSheet();
        },
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: widget.categoryColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.categoryColor.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.black, size: 28),
        ),
      ),
    );
  }

  // ─── Add Item Type Selector Sheet ────────────────────────────────
  void _showAddItemSheet() {
    final dark = AppTheme.isDarkMode(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Container(
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppTheme.border(context)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Add to ${widget.categoryName}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppTheme.tp(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose the type of memory to save',
                style: TextStyle(
                    fontSize: 14, color: AppTheme.ts(context)),
              ),
              const SizedBox(height: 28),
              _buildSheetAction(
                icon: Icons.text_fields_rounded,
                title: 'Text',
                subtitle: 'Write a note, thought, or idea',
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showTextInputSheet();
                },
              ),
              const SizedBox(height: 12),
              _buildSheetAction(
                icon: Icons.link_rounded,
                title: 'Link',
                subtitle: 'Save a URL or web link',
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showLinkInputSheet();
                },
              ),
              const SizedBox(height: 12),
              _buildSheetAction(
                icon: Icons.image_rounded,
                title: 'Image',
                subtitle: 'Save an image memory',
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _addItem(_SampleItem(
                    'New Image',
                    'Image added to ${widget.categoryName}',
                    'Just now',
                    'image',
                  ));
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetCtx),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              SizedBox(
                  height: MediaQuery.of(sheetCtx).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }

  // ─── Text Input Sheet ────────────────────────────────────────────
  void _showTextInputSheet() {
    final titleC = TextEditingController();
    final contentC = TextEditingController();

    final dark = AppTheme.isDarkMode(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: AppTheme.border(context)),
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Add Text Memory',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppTheme.tp(context),
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(titleC, 'Title'),
                const SizedBox(height: 14),
                _buildTextField(contentC, 'Content',
                    maxLines: 5, minLines: 3),
                const SizedBox(height: 24),
                _buildSaveButton('Save Memory', () {
                  final title = titleC.text.trim();
                  final content = contentC.text.trim();
                  if (title.isEmpty && content.isEmpty) return;
                  _addItem(_SampleItem(
                    title.isNotEmpty ? title : 'Untitled',
                    content,
                    'Just now',
                    'text',
                  ));
                  Navigator.pop(sheetCtx);
                }),
                SizedBox(
                    height: MediaQuery.of(sheetCtx).padding.bottom + 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Link Input Sheet ────────────────────────────────────────────
  void _showLinkInputSheet() {
    final urlC = TextEditingController();
    final noteC = TextEditingController();

    final dark = AppTheme.isDarkMode(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: AppTheme.border(context)),
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Add Link',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppTheme.tp(context),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: urlC,
                  style:
                      TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: 'URL',
                    hintText: 'https://',
                    hintStyle:
                        TextStyle(color: AppTheme.tt(context)),
                    labelStyle: TextStyle(
                        color: AppTheme.ts(context), fontSize: 14),
                    filled: true,
                    fillColor: dark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    prefixIcon: Icon(Icons.link_rounded,
                        color: AppTheme.tt(context), size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppTheme.neonGreen, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _buildTextField(noteC, 'Note (optional)',
                    maxLines: 3, minLines: 2),
                const SizedBox(height: 24),
                _buildSaveButton('Save Link', () {
                  final url = urlC.text.trim();
                  if (url.isEmpty) return;
                  _addItem(_SampleItem(
                    url,
                    noteC.text.trim(),
                    'Just now',
                    'link',
                  ));
                  Navigator.pop(sheetCtx);
                }),
                SizedBox(
                    height: MediaQuery.of(sheetCtx).padding.bottom + 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────
  void _addItem(_SampleItem item) {
    HapticFeedback.lightImpact();
    setState(() {
      _items.insert(0, item);
    });
  }

  Widget _buildTextField(TextEditingController ctrl, String label,
      {int maxLines = 1, int minLines = 1}) {
    final dark = AppTheme.isDarkMode(context);
    return TextField(
      controller: ctrl,
      style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
      textCapitalization: TextCapitalization.sentences,
      maxLines: maxLines,
      minLines: minLines,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        labelStyle:
            TextStyle(color: AppTheme.ts(context), fontSize: 14),
        filled: true,
        fillColor: dark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppTheme.neonGreen, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSaveButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.neonGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final dark = AppTheme.isDarkMode(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: dark ? Colors.white.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.neonGreen.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.neonGreen, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppTheme.tp(context))),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.ts(context))),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppTheme.tt(context), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(_SampleItem item, int index) {
    final dark = AppTheme.isDarkMode(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 60)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF141418) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border(context)),
          boxShadow: dark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: widget.categoryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _typeIcon(item.type),
                    color: widget.categoryColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.tp(context),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withOpacity(0.2),
                  size: 22,
                ),
              ],
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.ts(context),
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 10),
            // Time + type badge
            Row(
              children: [
                Text(
                  item.time,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.type.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.3),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleItem {
  final String title;
  final String description;
  final String time;
  final String type; // 'text', 'link', 'image'

  _SampleItem(this.title, this.description, this.time, this.type);
}
