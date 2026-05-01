import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/memory_item.dart';

/// AI Service for Memory AI — uses Google Gemini to answer questions
/// based on the user's saved memories.
class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  static const String _apiKey = 'AIzaSyB5BmHsns8GorgXVMoGS6CeE2kFWbntHso';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  /// Build a structured context string from memory items
  String buildContext(List<MemoryItem> items) {
    if (items.isEmpty) return 'No saved memories yet.';

    final buffer = StringBuffer();
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final textPreview = item.extractedText.length > 500
          ? '${item.extractedText.substring(0, 500)}...'
          : item.extractedText;

      buffer.writeln('--- Memory ${i + 1} ---');
      buffer.writeln('Title: ${item.title}');
      buffer.writeln('Category: ${item.category}');
      if (textPreview.isNotEmpty) {
        buffer.writeln('Content: "$textPreview"');
      }
      buffer.writeln('Date: ${item.createdAt.toIso8601String().split('T').first}');
      buffer.writeln();
    }
    return buffer.toString();
  }

  /// Filter relevant items based on keyword matching
  List<MemoryItem> filterRelevantData(String query, List<MemoryItem> items) {
    if (items.isEmpty) return [];

    final queryWords = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 2).toList();
    if (queryWords.isEmpty) return items.take(30).toList();

    // Score each item by keyword match count
    final scored = <MapEntry<MemoryItem, int>>[];
    for (final item in items) {
      int score = 0;
      final searchText =
          '${item.title} ${item.extractedText} ${item.category}'.toLowerCase();
      for (final word in queryWords) {
        if (searchText.contains(word)) score++;
      }
      if (score > 0) {
        scored.add(MapEntry(item, score));
      }
    }

    // Sort by score descending
    scored.sort((a, b) => b.value.compareTo(a.value));

    // Return top matches, or recent items if no keyword match
    if (scored.isEmpty) {
      return items.take(20).toList();
    }
    return scored.take(20).map((e) => e.key).toList();
  }

  /// Send a message to Gemini with context from saved memories
  Future<String> sendMessage(String userMessage, List<MemoryItem> allItems) async {
    try {
      // Filter relevant items for performance
      final relevantItems = filterRelevantData(userMessage, allItems);
      final context = buildContext(relevantItems);

      final systemPrompt = '''You are Memory AI, a helpful assistant for a personal memory/note-taking app. 
Your job is to answer questions based on the user's saved data below.
Be concise, accurate, and helpful. If the data doesn't contain relevant information, say so honestly.
Format your responses clearly. Use bullet points for lists.

=== USER'S SAVED MEMORIES ===
$context
=== END OF DATA ===''';

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': '$systemPrompt\n\nUser question: $userMessage'}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final parts = candidates[0]['content']['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            return parts[0]['text'] ?? 'No response generated.';
          }
        }
        return 'No response generated.';
      } else {
        final errorData = jsonDecode(response.body);
        final errorMsg = errorData['error']?['message'] ?? 'Unknown error';
        return 'Sorry, I encountered an error: $errorMsg';
      }
    } catch (e) {
      return 'Sorry, I couldn\'t connect to the AI service. Please check your internet connection and try again.';
    }
  }
}
