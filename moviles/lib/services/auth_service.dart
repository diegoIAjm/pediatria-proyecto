import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../utils/session_manager.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<UserModel> login(String usuario, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'usuario': usuario, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = UserModel.fromJson(data);
      // 🔴 Guardar sesión automáticamente al hacer login
      await SessionManager.saveSession(user);
      return user;
    } else if (response.statusCode == 401) {
      throw Exception('Usuario o contraseña incorrectos');
    } else {
      throw Exception('Error del servidor');
    }
  }

  Future<void> logout() async {
    final token = await SessionManager.getToken();

    // Notificar al servidor (si falla, igual limpiamos localmente)
    try {
      await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      // Si el servidor no responde, continuamos con el logout local
    }

    // Siempre limpiar sesión local
    await SessionManager.clearSession();
  }
}
