import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/memory_item.dart';
import '../services/ai_service.dart';

class ChatViewModel extends ChangeNotifier {
  final AIService _aiService = AIService();

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  bool _isTyping = false;
  bool get isTyping => _isTyping;

  /// Send a user message and get AI response
  Future<void> sendMessage(String text, List<MemoryItem> memoryItems) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    _isTyping = true;
    notifyListeners();

    // Get AI response
    final responseText = await _aiService.sendMessage(text.trim(), memoryItems);

    // Add AI message
    final aiMessage = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      text: responseText,
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(aiMessage);
    _isTyping = false;
    notifyListeners();
  }

  /// Clear all chat messages
  void clearChat() {
    _messages = [];
    notifyListeners();
  }
}
