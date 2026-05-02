import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/memory_item.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000';
  String? _token;

  // Silent authentication to get a JWT token for testing
  Future<void> _ensureAuth() async {
    if (_token != null) return;

    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');

    if (_token == null) {
      // Try to login, if fails, signup
      final email = 'testuser@example.com';
      final password = 'password123';

      try {
        var response = await http.post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        );

        if (response.statusCode != 200 && response.statusCode != 201) {
          // Signup if login failed (e.g. user doesn't exist)
          response = await http.post(
            Uri.parse('$baseUrl/auth/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          );
        }

        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = jsonDecode(response.body);
          _token = data['accessToken'];
          await prefs.setString('jwt_token', _token!);
        } else {
          print('Auth Failed: ${response.body}');
        }
      } catch (e) {
        print('Network error during auth: $e');
      }
    }
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<String?> _uploadImage(String localPath) async {
    final file = File(localPath);
    if (!await file.exists()) return null;

    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/memories/upload'));
    request.headers['Authorization'] = 'Bearer $_token';
    request.files.add(await http.MultipartFile.fromPath('image', localPath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['imageUrl']; // Returns the Cloudinary URL
    }
    print('Failed to upload image: ${response.body}');
    return null;
  }

  Future<List<MemoryItem>> fetchMemories() async {
    await _ensureAuth();
    try {
      final response = await http.get(Uri.parse('$baseUrl/memories'), headers: _headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MemoryItem.fromMap(json)).toList();
      }
    } catch (e) {
      print('Fetch memories error: $e');
    }
    return [];
  }

  Future<void> createMemory(MemoryItem item) async {
    await _ensureAuth();
    
    // If the memory has a local image path, upload it to Cloudinary first
    String? finalImageUrl = item.imageUrl;
    if (finalImageUrl != null && !finalImageUrl.startsWith('http')) {
      final cloudUrl = await _uploadImage(finalImageUrl);
      if (cloudUrl != null) {
        finalImageUrl = cloudUrl;
      }
    }

    final payload = {
      'title': item.title,
      'extractedText': item.extractedText,
      'url': item.url,
      'imageUrl': finalImageUrl,
      'category': item.category,
    };

    try {
      await http.post(
        Uri.parse('$baseUrl/memories'),
        headers: _headers,
        body: jsonEncode(payload),
      );
    } catch (e) {
      print('Create memory error: $e');
    }
  }

  Future<void> updateMemory(String id, MemoryItem item) async {
    await _ensureAuth();
    
    String? finalImageUrl = item.imageUrl;
    if (finalImageUrl != null && !finalImageUrl.startsWith('http')) {
      final cloudUrl = await _uploadImage(finalImageUrl);
      if (cloudUrl != null) {
        finalImageUrl = cloudUrl;
      }
    }

    final payload = {
      'title': item.title,
      'extractedText': item.extractedText,
      'url': item.url,
      'imageUrl': finalImageUrl,
      'category': item.category,
    };

    try {
      await http.patch(
        Uri.parse('$baseUrl/memories/$id'),
        headers: _headers,
        body: jsonEncode(payload),
      );
    } catch (e) {
      print('Update memory error: $e');
    }
  }

  Future<void> deleteMemory(String id) async {
    await _ensureAuth();
    try {
      await http.delete(Uri.parse('$baseUrl/memories/$id'), headers: _headers);
    } catch (e) {
      print('Delete memory error: $e');
    }
  }

  // --- Chat API Endpoints ---

  Future<List<ChatSession>> fetchChatSessions() async {
    await _ensureAuth();
    try {
      final response = await http.get(Uri.parse('$baseUrl/chat/sessions'), headers: _headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ChatSession.fromMap(json)).toList();
      }
    } catch (e) {
      print('Fetch chat sessions error: $e');
    }
    return [];
  }

  Future<ChatSession?> createChatSession(String title) async {
    await _ensureAuth();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/sessions'),
        headers: _headers,
        body: jsonEncode({'title': title}),
      );
      if (response.statusCode == 201) {
        return ChatSession.fromMap(jsonDecode(response.body));
      }
    } catch (e) {
      print('Create chat session error: $e');
    }
    return null;
  }

  Future<List<ChatMessage>> fetchChatMessages(String sessionId) async {
    await _ensureAuth();
    try {
      final response = await http.get(Uri.parse('$baseUrl/chat/sessions/$sessionId/messages'), headers: _headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ChatMessage.fromMap(json)).toList();
      }
    } catch (e) {
      print('Fetch chat messages error: $e');
    }
    return [];
  }

  Future<void> addChatMessage(String sessionId, ChatMessage msg) async {
    await _ensureAuth();

    String? finalImageUrl = msg.imageUrl;
    if (finalImageUrl != null && !finalImageUrl.startsWith('http')) {
      final cloudUrl = await _uploadImage(finalImageUrl);
      if (cloudUrl != null) {
        finalImageUrl = cloudUrl;
      }
    }

    final payload = {
      'role': msg.isUser ? 'user' : 'ai',
      'text': msg.text,
      'imageUrl': finalImageUrl,
    };

    try {
      await http.post(
        Uri.parse('$baseUrl/chat/sessions/$sessionId/messages'),
        headers: _headers,
        body: jsonEncode(payload),
      );
    } catch (e) {
      print('Add chat message error: $e');
    }
  }
}
