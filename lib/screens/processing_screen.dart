import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/memory_item.dart';
import '../services/ocr_service.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../widgets/glass_card.dart';
import '../widgets/background_wrapper.dart';

class ProcessingScreen extends StatefulWidget {
  final File imageFile;
  final String? initialCategory;
  final MemoryItem? existingItem;

  const ProcessingScreen({super.key, required this.imageFile, this.initialCategory, this.existingItem});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  final OcrService _ocrService = OcrService();
  bool _isProcessing = true;
  bool _isSaving = false;
  String _extractedText = '';
  final TextEditingController _titleController = TextEditingController();
  String _category = '';
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _processImage();
  }

  Future<void> _processImage() async {
    final text = await _ocrService.extractText(widget.imageFile.path);
    final title = _ocrService.extractTitle(text);
    final category = _ocrService.extractCategory(text);

    if (mounted) {
      setState(() {
        _extractedText = text;
        _titleController.text = title;
        _category = widget.initialCategory ?? category;
        _isProcessing = false;
      });
      _fadeController.forward();
    }
  }

  Future<void> _saveMemory() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(widget.imageFile.path)}';
      final savedImage = await widget.imageFile.copy('${appDir.path}/$fileName');

      final newItem = MemoryItem(
        title: _titleController.text.trim().isEmpty ? 'Image Memory' : _titleController.text.trim(),
        imageUrl: savedImage.path,
        extractedText: _extractedText,
        category: _category,
        createdAt: DateTime.now(),
      );

      if (mounted) {
        if (widget.existingItem != null) {
          final updatedItem = newItem.copyWith(
            id: widget.existingItem!.id,
            createdAt: widget.existingItem!.createdAt,
          );
          await Provider.of<MemoryViewModel>(context, listen: false).updateItem(widget.existingItem!.id!, updatedItem);
        } else {
          await Provider.of<MemoryViewModel>(context, listen: false).saveItem(newItem);
        }
        HapticFeedback.heavyImpact();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: AppTheme.neonGreen, size: 20),
                  SizedBox(width: 12),
                  Text('Memory saved successfully!',
                      style: TextStyle(fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                ],
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              backgroundColor: AppTheme.darkCard,
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _ocrService.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _isProcessing ? 'Analyzing...' : 'Review Memory',
            key: ValueKey(_isProcessing),
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
        actions: [
          if (!_isProcessing)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _isSaving
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.neonGreen,
                        ),
                      ),
                    )
                  : TextButton.icon(
                      onPressed: _saveMemory,
                      icon: const Icon(Icons.check_rounded, size: 20, color: AppTheme.neonGreen),
                      label: const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.neonGreen,
                        ),
                      ),
                    ),
            ),
        ],
      ),
      body: BackgroundWrapper(
        useSafeArea: false,
        child: SafeArea(
          child: _isProcessing ? _buildProcessingState() : _buildResultState(),
        ),
      ),
    );
  }

  Widget _buildProcessingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated processing indicator
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.neonGreen.withOpacity(0.08),
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.neonGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Extracting text with AI',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Analyzing your image...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultState() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image preview
            GlassCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 20,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  widget.imageFile,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title Input
            TextField(
              controller: _titleController,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
              decoration: InputDecoration(
                hintText: 'Add a title (optional)',
                hintStyle: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textTertiary,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 10),

            // Category chip
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.neonGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.label_rounded, size: 14, color: AppTheme.neonGreen.withOpacity(0.7)),
                    const SizedBox(width: 6),
                    Text(
                      _category,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.neonGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Extracted text section
            Row(
              children: [
                const Text(
                  'Extracted Text',
                  style: AppTheme.headingSmall,
                ),
                const Spacer(),
                if (_extractedText.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: _extractedText));
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Copied to clipboard',
                              style: TextStyle(color: AppTheme.textPrimary)),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: AppTheme.darkCard,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_rounded, size: 14, color: Colors.white.withOpacity(0.3)),
                        const SizedBox(width: 4),
                        Text('Copy', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 16,
              child: SelectableText(
                _extractedText.isEmpty
                    ? 'No recognizable text found in the image.'
                    : _extractedText,
                style: TextStyle(
                  fontSize: 15,
                  color: _extractedText.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary,
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
