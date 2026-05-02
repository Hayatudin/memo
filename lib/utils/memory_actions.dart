import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/memory_item.dart';
import '../screens/processing_screen.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../theme/app_theme.dart';

class MemoryActions {
  static void showAddBottomSheet(BuildContext context, {MemoryItem? existingItem}) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final dark = AppTheme.isDarkMode(context);
        return Container(
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                existingItem == null ? 'Add Memory' : 'Update Memory',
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
                style: TextStyle(fontSize: 14, color: AppTheme.ts(context)),
              ),
              const SizedBox(height: 28),
              _buildAction(
                sheetContext,
                icon: Icons.text_fields_rounded,
                title: 'Text',
                subtitle: 'Write a note, thought, or idea',
                onTap: () {
                  Navigator.pop(sheetContext);
                  showTextInputSheet(context, existingItem: existingItem);
                },
              ),
              const SizedBox(height: 12),
              _buildAction(
                sheetContext,
                icon: Icons.link_rounded,
                title: 'Link',
                subtitle: 'Save a URL or web link',
                onTap: () {
                  Navigator.pop(sheetContext);
                  showLinkInputSheet(context, existingItem: existingItem);
                },
              ),
              const SizedBox(height: 12),
              _buildAction(
                sheetContext,
                icon: Icons.image_rounded,
                title: 'Image',
                subtitle: 'Take a photo or upload from gallery',
                onTap: () {
                  Navigator.pop(sheetContext);
                  showImagePickerSheet(context, existingItem: existingItem);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(sheetContext).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }

  static void showImagePickerSheet(BuildContext context, {MemoryItem? existingItem}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final dark = AppTheme.isDarkMode(context);
        return Container(
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                existingItem == null ? 'Add Image' : 'Update Image',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppTheme.tp(context),
                ),
              ),
              const SizedBox(height: 28),
              _buildAction(
                sheetContext,
                icon: Icons.camera_alt_rounded,
                title: 'Take Photo',
                subtitle: 'Capture with camera',
                onTap: () => _pickImage(context, sheetContext, ImageSource.camera, existingItem: existingItem),
              ),
              const SizedBox(height: 12),
              _buildAction(
                sheetContext,
                icon: Icons.photo_library_rounded,
                title: 'Upload from Gallery',
                subtitle: 'Choose an existing photo',
                onTap: () => _pickImage(context, sheetContext, ImageSource.gallery, existingItem: existingItem),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Cancel', style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              SizedBox(height: MediaQuery.of(sheetContext).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }

  static void showTextInputSheet(BuildContext context, {MemoryItem? existingItem}) {
    final titleController = TextEditingController(text: existingItem?.title);
    final contentController = TextEditingController(text: existingItem?.extractedText);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final dark = AppTheme.isDarkMode(context);
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightSurface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: AppTheme.border(context)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      existingItem == null ? 'Add Text Memory' : 'Update Text Memory',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.tp(context)),
                    ),
                    if (existingItem != null && existingItem.imageUrl != null)
                      IconButton(
                        icon: const Icon(Icons.image_rounded, color: AppTheme.neonGreen),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          showImagePickerSheet(context, existingItem: existingItem);
                        },
                        tooltip: 'Change Image',
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    filled: true,
                    fillColor: AppTheme.iconBg(context),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  minLines: 3,
                  style: TextStyle(color: AppTheme.tp(context), fontSize: 15),
                  decoration: InputDecoration(
                    labelText: 'Content',
                    filled: true,
                    fillColor: AppTheme.iconBg(context),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () async {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();
                    if (title.isEmpty && content.isEmpty) return;
                    Navigator.pop(sheetContext);
                    
                    if (existingItem != null) {
                      final updatedItem = MemoryItem(
                        id: existingItem.id,
                        title: title,
                        extractedText: content,
                        category: existingItem.category,
                        createdAt: existingItem.createdAt,
                        url: existingItem.url,
                        imageUrl: existingItem.imageUrl,
                      );
                      await Provider.of<MemoryViewModel>(context, listen: false).updateItem(existingItem.id!, updatedItem);
                    } else {
                      await Provider.of<MemoryViewModel>(context, listen: false).saveTextMemory(title, content);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(color: AppTheme.neonGreen, borderRadius: BorderRadius.circular(16)),
                    child: Center(
                      child: Text(
                        existingItem == null ? 'Save Memory' : 'Update Memory',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: MediaQuery.of(sheetContext).padding.bottom + 8),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showLinkInputSheet(BuildContext context, {MemoryItem? existingItem}) {
    final urlController = TextEditingController(text: existingItem?.url);
    final noteController = TextEditingController(text: existingItem?.extractedText);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final dark = AppTheme.isDarkMode(context);
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1A1A1F) : AppTheme.lightSurface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: AppTheme.border(context)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 24), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(2)))),
                Text(existingItem == null ? 'Add Link' : 'Update Link', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.tp(context))),
                const SizedBox(height: 20),
                TextField(
                  controller: urlController,
                  decoration: InputDecoration(labelText: 'URL', filled: true, fillColor: AppTheme.iconBg(context), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Note (optional)', filled: true, fillColor: AppTheme.iconBg(context), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () async {
                    final url = urlController.text.trim();
                    final note = noteController.text.trim();
                    if (url.isEmpty) return;
                    Navigator.pop(sheetContext);
                    
                    if (existingItem != null) {
                      final updatedItem = MemoryItem(
                        id: existingItem.id,
                        title: note.isNotEmpty ? note : url,
                        url: url,
                        extractedText: note,
                        category: existingItem.category,
                        createdAt: existingItem.createdAt,
                        imageUrl: existingItem.imageUrl,
                      );
                      await Provider.of<MemoryViewModel>(context, listen: false).updateItem(existingItem.id!, updatedItem);
                    } else {
                      await Provider.of<MemoryViewModel>(context, listen: false).saveLinkMemory(url, note);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(color: AppTheme.neonGreen, borderRadius: BorderRadius.circular(16)),
                    child: Center(child: Text(existingItem == null ? 'Save Link' : 'Update Link', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black))),
                  ),
                ),
                SizedBox(height: MediaQuery.of(sheetContext).padding.bottom + 8),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildAction(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    final dark = AppTheme.isDarkMode(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: dark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.neonGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppTheme.neonGreen, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.tp(context))),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: AppTheme.ts(context))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickImage(BuildContext context, BuildContext sheetContext, ImageSource source, {MemoryItem? existingItem}) async {
    Navigator.pop(sheetContext);
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProcessingScreen(
            imageFile: File(image.path),
            existingItem: existingItem,
          ),
        ),
      );
    }
  }
}
