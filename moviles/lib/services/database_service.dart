import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseService {
  static const String _messagesKey = 'chat_messages';

  static Future<void> insertMessage(String role, String content) async {
    final prefs = await SharedPreferences.getInstance();
    final messages = await getMessages();

    messages.add({
      'role': role,
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    });

    // Limitar a 100 mensajes
    if (messages.length > 100) {
      messages.removeAt(0);
    }

    await prefs.setString(_messagesKey, jsonEncode(messages));
  }

  static Future<List<Map<String, dynamic>>> getMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_messagesKey);

    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> clearMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_messagesKey);
  }
}
