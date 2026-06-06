import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_model.dart';
import '../utils/session_manager.dart';

class DashboardService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<DashboardModel> getStats() async {
    final token = await SessionManager.getToken();

    // Debug: ver qué valor tiene el token
    print('TOKEN: $token');

    if (token == null) {
      throw Exception('No hay token guardado');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/stats'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return DashboardModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al cargar estadísticas');
    }
  }
}
