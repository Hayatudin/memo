import 'package:flutter/material.dart';
import '../models/memory_item.dart';
import '../services/api_service.dart';

class MemoryViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<MemoryItem> _items = [];
  List<MemoryItem> get items => _items;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  MemoryViewModel() {
    loadItems();
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawItems = await _apiService.fetchMemories();
      _items = rawItems.map((item) {
        // Map unknown categories like 'Receipt' to 'Resources' so they show up in the UI
        final validCategories = ['Entertainment', 'Ideas', 'Music', 'Tech', 'Books', 'Resources'];
        if (validCategories.contains(item.category)) return item;
        
        String mappedCategory = 'Resources';
        if (item.category == 'Receipt' || item.category == 'Travel' || item.category == 'Work' || item.category == 'General') {
          mappedCategory = 'Resources';
        } else if (item.category == 'Recipe' || item.category == 'Idea') {
          mappedCategory = 'Ideas';
        }

        return MemoryItem(
          id: item.id,
          title: item.title,
          imageUrl: item.imageUrl,
          url: item.url,
          extractedText: item.extractedText,
          category: mappedCategory,
          createdAt: item.createdAt,
        );
      }).toList();
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      print("Error loading items: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveItem(MemoryItem item) async {
    try {
      await _apiService.createMemory(item);
      await loadItems(); // Refresh the list
    } catch (e) {
      print("Error saving item: $e");
    }
  }

  Future<void> updateItem(String id, MemoryItem item) async {
    try {
      await _apiService.updateMemory(id, item);
      await loadItems(); // Refresh the list
    } catch (e) {
      print("Error updating item: $e");
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _apiService.deleteMemory(id);
      await loadItems(); // Refresh the list
    } catch (e) {
      print("Error deleting item: $e");
    }
  }

  Future<void> saveTextMemory(String title, String content, {String category = 'Ideas'}) async {
    final newItem = MemoryItem(
      title: title.isEmpty ? 'Untitled Text' : title,
      extractedText: content,
      category: category,
      createdAt: DateTime.now(),
    );
    await saveItem(newItem);
  }

  Future<void> saveLinkMemory(String url, String note, {String category = 'Resources'}) async {
    final newItem = MemoryItem(
      title: note.trim().isNotEmpty ? note : url,
      url: url,
      extractedText: note,
      category: category,
      createdAt: DateTime.now(),
    );
    await saveItem(newItem);
  }
}
