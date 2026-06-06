import 'dart:convert';
import 'package:http/http.dart' as http;

class OllamaService {
  // Para emulador Android usa 10.0.2.2, para Windows local usa localhost
  static const String baseUrl = 'http://localhost:8000/api'; // Cambia a 10.0.2.2 si es Android
  static const String model = "mistral"; // o "llama2", "medllama2"

  static Future<String> sendMessage(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/generate'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"model": model, "prompt": prompt, "stream": false}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'];
      } else {
        return "Error: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      return "Error de conexión: $e\nAsegúrate que Ollama esté corriendo en $baseUrl";
    }
  }
}
