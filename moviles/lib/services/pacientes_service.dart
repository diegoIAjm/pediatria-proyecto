import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/paciente_model.dart';
import '../utils/session_manager.dart';

class PacientesService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<List<PacienteModel>> getPacientes() async {
    final token = await SessionManager.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/pacientes/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => PacienteModel.fromJson(e)).toList();
    }
    throw Exception('Error al cargar pacientes');
  }

  Future<PacienteModel> crearPaciente(String nombre, int edad, String diagnostico) async {
    final token = await SessionManager.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/pacientes/'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'nombre': nombre, 'edad': edad, 'diagnostico': diagnostico}),
    );
    if (response.statusCode == 200) return PacienteModel.fromJson(jsonDecode(response.body));
    throw Exception('Error al crear paciente');
  }

  Future<void> eliminarPaciente(int id) async {
    final token = await SessionManager.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/pacientes/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) throw Exception('Error al eliminar paciente');
  }

  Future<PacienteModel> actualizarPaciente(int id, String nombre, int edad, String diagnostico) async {
    final token = await SessionManager.getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/pacientes/$id'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'nombre': nombre, 'edad': edad, 'diagnostico': diagnostico}),
    );
    if (response.statusCode == 200) return PacienteModel.fromJson(jsonDecode(response.body));
    throw Exception('Error al actualizar paciente');
  }
}