import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/usuario_model.dart';
import '../utils/session_manager.dart';

class UsuariosService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<List<UsuarioModel>> getUsuarios() async {
    final token = await SessionManager.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/usuarios/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => UsuarioModel.fromJson(e)).toList();
    }
    throw Exception('Error al cargar usuarios');
  }

  Future<UsuarioModel> crearUsuario(String nombre, String email, String username, String password, String rol) async {
    final token = await SessionManager.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios/'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'nombre': nombre, 'email': email, 'username': username, 'password': password, 'rol': rol}),
    );
    if (response.statusCode == 200) return UsuarioModel.fromJson(jsonDecode(response.body));
    final error = jsonDecode(response.body)['detail'] ?? 'Error al crear usuario';
    throw Exception(error);
  }

  Future<void> toggleActivo(int id, bool activo) async {
    final token = await SessionManager.getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/usuarios/$id'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'activo': activo}),
    );
    if (response.statusCode != 200) throw Exception('Error al actualizar usuario');
  }
}