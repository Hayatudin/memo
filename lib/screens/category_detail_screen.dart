import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../models/memory_item.dart';
import '../viewmodels/memory_viewmodel.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'processing_screen.dart';
import '../services/api_service.dart';
import '../utils/memory_actions.dart';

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
  // Search functionality variables
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  // Type filter: 'All', 'Text', 'Link', 'Image'
  String _selectedTypeFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MemoryItem> _getFilteredItems(List<MemoryItem> allItems) {
    // 1. Filter by Type
    var filtered = allItems;
    if (_selectedTypeFilter != 'All') {
      filtered = filtered.where((item) {
        if (_selectedTypeFilter == 'Link') return item.url != null;
        if (_selectedTypeFilter == 'Image') return item.imageUrl != null;
        if (_selectedTypeFilter == 'Text') return item.url == null && item.imageUrl == null;
        return true;
      }).toList();
    }
    
    // 2. Filter by Search Query
    if (_searchQuery.isEmpty) return filtered;
    final q = _searchQuery.toLowerCase();
    return filtered.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.extractedText.toLowerCase().contains(q) ||
          (item.url?.toLowerCase().contains(q) ?? false);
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
    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      backgroundColor: dark ? Colors.black : AppTheme.lightBg,
      body: Consumer<MemoryViewModel>(
        builder: (context, viewModel, child) {
          final allItems = viewModel.items.where((i) => i.category == widget.categoryName).toList();
          final items = _getFilteredItems(allItems);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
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

          // ═══ ITEM COUNT & FILTERS ═══
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Text(
                    _isSearching && _searchQuery.isNotEmpty
                        ? '${items.length} result${items.length != 1 ? 's' : ''}'
                        : '${items.length} Items',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ts(context),
                    ),
                  ),
                  const Spacer(),
                  // Filter Pills
                  _buildTypeFilter(context, 'All'),
                  const SizedBox(width: 8),
                  _buildTypeFilter(context, 'Text'),
                  const SizedBox(width: 8),
                  _buildTypeFilter(context, 'Link'),
                  const SizedBox(width: 8),
                  _buildTypeFilter(context, 'Image'),
                ],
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
      );
     },
    ),

      // ═══ FAB ═══
      floatingActionButton: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          MemoryActions.showAddBottomSheet(context);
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

  Widget _buildTypeFilter(BuildContext context, String type) {
    final isSelected = _selectedTypeFilter == type;
    final dark = AppTheme.isDarkMode(context);
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _selectedTypeFilter = type;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? widget.categoryColor : (dark ? const Color(0xFF1C1C1E) : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          type,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.black : AppTheme.tp(context),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(MemoryItem item, int index) {
    final dark = AppTheme.isDarkMode(context);
    final String typeStr = item.url != null ? 'link' : (item.imageUrl != null ? 'image' : 'text');
    final String displaySubtitle = typeStr == 'link'
        ? (item.extractedText.isNotEmpty ? item.extractedText : (item.title != item.url ? item.title : ''))
        : (item.extractedText.isNotEmpty ? item.extractedText : (item.url ?? ''));
    final String displayTime = _timeAgo(item.createdAt);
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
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
                          _typeIcon(typeStr),
                          color: widget.categoryColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: typeStr == 'link' ? () {
                            Clipboard.setData(ClipboardData(text: item.url!));
                            HapticFeedback.lightImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Link copied to clipboard', style: TextStyle(color: Colors.white)),
                                backgroundColor: Color(0xFF222225),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          } : null,
                          child: Text(
                            typeStr == 'link' ? item.url! : item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: typeStr == 'link' ? Colors.white : AppTheme.tp(context),
                              letterSpacing: -0.2,
                              decoration: typeStr == 'link' ? TextDecoration.underline : TextDecoration.none,
                              decorationColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                        child: PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded, color: AppTheme.tt(context), size: 20),
                          color: dark ? const Color(0xFF1E1E22) : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.zero,
                          elevation: 8,
                          onSelected: (value) {
                            if (value == 'delete') {
                              context.read<MemoryViewModel>().deleteItem(item.id!);
                            } else if (value == 'edit') {
                              if (item.url != null) {
                                MemoryActions.showLinkInputSheet(context, existingItem: item);
                              } else {
                                MemoryActions.showTextInputSheet(context, existingItem: item);
                              }
                            }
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
                    ],
                  ),
                  if (displaySubtitle.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      displaySubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.ts(context),
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Time + type badge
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
                            Icon(_typeIcon(typeStr), color: AppTheme.tt(context), size: 14),
                            const SizedBox(width: 4),
                            Text(
                              typeStr[0].toUpperCase() + typeStr.substring(1),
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
                              displayTime,
                              style: TextStyle(fontSize: 11, color: AppTheme.ts(context), fontWeight: FontWeight.w500)
                            )
                          ]
                        )
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
              const SizedBox(width: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Builder(
                    builder: (context) {
                      String finalUrl = item.imageUrl!;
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
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: AppTheme.iconBg(context),
                            child: Icon(Icons.broken_image_rounded, color: AppTheme.ts(context), size: 20),
                          ),
                        );
                      } else {
                        return Image.file(
                          File(finalUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: AppTheme.iconBg(context),
                            child: Icon(Icons.broken_image_rounded, color: AppTheme.ts(context), size: 20),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
