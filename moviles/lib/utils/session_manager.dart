import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../models/user_model.dart';

class SessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  static Future<void> saveSession(UserModel user) async {
    html.window.localStorage[_tokenKey] = user.token;
    html.window.localStorage[_userKey] = jsonEncode({
      'id': user.id,
      'nombre': user.nombre,
      'email': user.email,
      'rol': user.rol,
    });
  }

  static Future<UserModel?> getUser() async {
    final userData = html.window.localStorage[_userKey];
    final token = html.window.localStorage[_tokenKey];
    if (userData == null || token == null) return null;
    final map = jsonDecode(userData);
    return UserModel(
      id: map['id'],
      nombre: map['nombre'],
      email: map['email'],
      rol: map['rol'],
      token: token,
    );
  }

  static Future<String?> getToken() async {
    return html.window.localStorage[_tokenKey];
  }

  static Future<void> clearSession() async {
    html.window.localStorage.remove(_tokenKey);
    html.window.localStorage.remove(_userKey);
  }
}