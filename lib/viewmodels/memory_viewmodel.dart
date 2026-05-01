import 'package:flutter/material.dart';
import '../models/memory_item.dart';
import '../services/database_service.dart';

class MemoryViewModel extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  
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
      _items = await _dbService.getItems();
    } catch (e) {
      print("Error loading items: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveItem(MemoryItem item) async {
    try {
      await _dbService.insertItem(item);
      await loadItems(); // Refresh the list
    } catch (e) {
      print("Error saving item: $e");
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      await _dbService.deleteItem(id);
      await loadItems(); // Refresh the list
    } catch (e) {
      print("Error deleting item: $e");
    }
  }
}
