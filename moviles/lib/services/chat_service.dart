import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_model.dart';
import '../utils/session_manager.dart';

class ChatService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<List<ChatMessageModel>> getMessages() async {
    final token = await SessionManager.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/chat/messages'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ChatMessageModel.fromJson(e)).toList();
    }
    throw Exception('Error al cargar mensajes');
  }

  Future<ChatMessageModel> sendMessage(String message) async {
    final token = await SessionManager.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/chat/send'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );
    if (response.statusCode == 200) return ChatMessageModel.fromJson(jsonDecode(response.body));
    throw Exception('Error al enviar mensaje');
  }
}