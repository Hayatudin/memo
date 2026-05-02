import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../widgets/glass_card.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/animations.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Widget _buildHighlightedText(
    String text,
    String query, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color color = AppTheme.textPrimary,
    int maxLines = 2,
  }) {
    if (query.isEmpty || text.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color),
      );
    }

    final lowerText = text.toLowerCase();
    final matches = query.allMatches(lowerText).toList();

    if (matches.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color),
      );
    }

    final List<TextSpan> spans = [];
    int lastMatchEnd = 0;

    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, match.start)));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: TextStyle(
          backgroundColor: AppTheme.neonGreen.withOpacity(0.25),
          color: AppTheme.neonGreen,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ));
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }

    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color),
        children: spans,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundWrapper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.08)),
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: AppTheme.textPrimary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Search',
                        style: AppTheme.headingLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GlassCard(
                    borderRadius: 16,
                    blur: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      autofocus: false,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search memories, texts...',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontWeight: FontWeight.w400),
                        border: InputBorder.none,
                        icon: Icon(Icons.search_rounded, color: AppTheme.neonGreen.withOpacity(0.7), size: 22),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded, color: Colors.white.withOpacity(0.3), size: 20),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  _searchController.clear();
                                  _focusNode.unfocus();
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Consumer<MemoryViewModel>(
                builder: (context, viewModel, child) {
                  if (_query.isEmpty) {
                    return _buildEmptySearchState();
                  }

                  final results = viewModel.items.where((item) {
                    return item.title.toLowerCase().contains(_query) ||
                        item.extractedText.toLowerCase().contains(_query);
                  }).toList();

                  if (results.isEmpty) {
                    return _buildNoResultsState();
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120),
                    itemCount: results.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Text(
                            '${results.length} result${results.length == 1 ? '' : 's'}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                        );
                      }

                      final item = results[index - 1];
                      final isImageValid = item.imageUrl != null && item.imageUrl!.isNotEmpty;

                      return FadeInItem(
                        index: index - 1,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  margin: const EdgeInsets.only(right: 14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: isImageValid ? null : AppTheme.neonGreen.withOpacity(0.08),
                                  ),
                                  child: isImageValid
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(14),
                                          child: item.imageUrl!.startsWith('http')
                                              ? Image.network(
                                                  item.imageUrl!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image_rounded,
                                                      color: AppTheme.neonGreen.withOpacity(0.4), size: 24),
                                                )
                                              : Image.file(
                                                  File(item.imageUrl!),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image_rounded,
                                                      color: AppTheme.neonGreen.withOpacity(0.4), size: 24),
                                                ),
                                        )
                                      : Icon(Icons.text_snippet_rounded,
                                          color: AppTheme.neonGreen.withOpacity(0.4), size: 24),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildHighlightedText(
                                        item.title,
                                        _query,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        maxLines: 1,
                                      ),
                                      if (item.extractedText.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        _buildHighlightedText(
                                          item.extractedText,
                                          _query,
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                          maxLines: 2,
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.06),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              item.category,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white.withOpacity(0.4),
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            _timeAgo(item.createdAt),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.white.withOpacity(0.25),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggestions',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildSuggestionChip('Photos', Icons.photo_outlined),
              _buildSuggestionChip('Ideas', Icons.lightbulb_outline),
              _buildSuggestionChip('Work', Icons.work_outline),
              _buildSuggestionChip('Receipts', Icons.receipt_long_outlined),
            ],
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.04),
                    ),
                    child: Icon(
                      Icons.search_rounded,
                      size: 44,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Search your memories',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.35),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Find by title or extracted text',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.04),
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 40,
              color: Colors.white.withOpacity(0.12),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No matches found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different keyword',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _searchController.text = label;
        _focusNode.requestFocus();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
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
}
