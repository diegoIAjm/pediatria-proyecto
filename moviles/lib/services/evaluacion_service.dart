import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/evaluacion_model.dart';
import '../models/prediccion_model.dart';
import '../utils/session_manager.dart';

class EvaluacionService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<EvaluacionModel> crearEvaluacion({
    required int pacienteId,
    required int edad,
    required String genero,
    required double peso,
    required double talla,
    required double perimetroBraquial,
    required double perimetroCintura,
    required double pliegueTricipital,
    required double circunferenciaMuscularBrazo,
    required double areaMuscularBrazo,
    required double areaGrasaBrazo,
  }) async {
    final token = await SessionManager.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/evaluaciones/'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'paciente_id': pacienteId,
        'edad': edad,
        'genero': genero,
        'peso': peso,
        'talla': talla,
        'perimetro_braquial': perimetroBraquial,
        'perimetro_cintura': perimetroCintura,
        'pliegue_tricipital': pliegueTricipital,
        'circunferencia_muscular_brazo': circunferenciaMuscularBrazo,
        'area_muscular_brazo': areaMuscularBrazo,
        'area_grasa_brazo': areaGrasaBrazo,
      }),
    );
    if (response.statusCode == 200) {
      return EvaluacionModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al guardar evaluación');
  }

  Future<EvaluacionPrediccionResponse> predecirRiesgo({
    required int pacienteId,
    required int edad,
    required String genero,
    required double peso,
    required double talla,
    required double perimetroBraquial,
    required double perimetroCintura,
    required double pliegueTricipital,
    required double circunferenciaMuscularBrazo,
    required double areaMuscularBrazo,
    required double areaGrasaBrazo,
  }) async {
    final token = await SessionManager.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/evaluaciones/predecir'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'paciente_id': pacienteId,
        'edad': edad,
        'genero': genero,
        'peso': peso,
        'talla': talla,
        'perimetro_braquial': perimetroBraquial,
        'perimetro_cintura': perimetroCintura,
        'pliegue_tricipital': pliegueTricipital,
        'circunferencia_muscular_brazo': circunferenciaMuscularBrazo,
        'area_muscular_brazo': areaMuscularBrazo,
        'area_grasa_brazo': areaGrasaBrazo,
      }),
    );
    if (response.statusCode == 200) {
      return EvaluacionPrediccionResponse.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error en predicción: ${response.statusCode}');
  }

Future<List<EvaluacionModel>> getEvaluacionesByPaciente(int pacienteId) async {
  try {
    final token = await SessionManager.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/evaluaciones/paciente/$pacienteId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    
    print('🔍 Status code: ${response.statusCode}');
    print('🔍 Response body: ${response.body}');
    
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      print('🔍 Data parsed: $data');
      return data.map((e) => EvaluacionModel.fromJson(e)).toList();
    } else {
      print('❌ Error: ${response.statusCode}');
      throw Exception('Error al cargar evaluaciones');
    }
  } catch (e) {
    print('❌ Excepción: $e');
    throw Exception('Error al cargar evaluaciones: $e');
  }
}

Future<EvaluacionPrediccionResponse> predecirConDatosEvaluacion(EvaluacionModel eval) async {
  return await predecirRiesgo(
    pacienteId: eval.pacienteId,
    edad: eval.edad,
    genero: eval.genero,
    peso: eval.peso ?? 0,
    talla: eval.talla ?? 0,
    perimetroBraquial: eval.perimetroBraquial ?? 0,
    perimetroCintura: eval.perimetroCintura ?? 0,
    pliegueTricipital: eval.pliegueTricipital ?? 0,
    circunferenciaMuscularBrazo: eval.circunferenciaMuscularBrazo ?? 0,
    areaMuscularBrazo: eval.areaMuscularBrazo ?? 0,
    areaGrasaBrazo: eval.areaGrasaBrazo ?? 0,
  );
}

}