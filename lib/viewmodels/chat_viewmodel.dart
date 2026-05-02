import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../models/memory_item.dart';
import '../services/ai_service.dart';
import '../services/api_service.dart';

class ChatViewModel extends ChangeNotifier {
  final AIService _aiService = AIService();
  final ApiService _apiService = ApiService();

  List<ChatSession> _sessions = [];
  List<ChatSession> get sessions => _sessions;

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  bool _isTyping = false;
  bool get isTyping => _isTyping;

  ChatViewModel() {
    loadSessions();
  }

  Future<void> loadSessions() async {
    _sessions = await _apiService.fetchChatSessions();
    notifyListeners();
  }

  Future<void> loadSession(String sessionId) async {
    _currentSessionId = sessionId;
    _messages = await _apiService.fetchChatMessages(sessionId);
    notifyListeners();
  }

  Future<void> createNewSession(String title) async {
    final session = await _apiService.createChatSession(title);
    if (session != null) {
      _currentSessionId = session.id;
      _messages = [];
      await loadSessions();
    }
  }

  bool _isCancelled = false;

  /// Send a user message and get AI response
  Future<void> sendMessage(String text, List<MemoryItem> memoryItems, {String? imageUrl}) async {
    if (text.trim().isEmpty && imageUrl == null) return;

    if (_currentSessionId == null) {
      await createNewSession(text.trim().isNotEmpty ? text.trim() : 'New Chat');
    }

    final currentSessionAtCall = _currentSessionId;
    _isCancelled = false;

    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      isUser: true,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    _isTyping = true;
    notifyListeners();

    // Save to backend
    await _apiService.addChatMessage(_currentSessionId!, userMessage);

    // Get AI response
    final responseText = await _aiService.sendMessage(text.trim(), memoryItems);

    // If chat was switched or cleared, don't append the response
    if (_currentSessionId != currentSessionAtCall) {
      return;
    }

    // Add AI message
    final aiMessage = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      text: responseText, // If stream was implemented, we would save partial.
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(aiMessage);
    _isTyping = false;
    notifyListeners();

    // Save AI response to backend
    await _apiService.addChatMessage(_currentSessionId!, aiMessage);
  }

  /// Stop AI generation
  void stopGeneration() {
    _isCancelled = true;
    _isTyping = false;
    notifyListeners();
  }

  /// Clear current chat (start new)
  void clearChat() {
    _currentSessionId = null;
    _messages = [];
    _isTyping = false;
    _isCancelled = true;
    notifyListeners();
  }
}
