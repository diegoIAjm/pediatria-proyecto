class PrediccionML {
  final String nivelRiesgo;
  final int codigoRiesgo;
  final Map<String, double> probabilidades;

  PrediccionML({
    required this.nivelRiesgo,
    required this.codigoRiesgo,
    required this.probabilidades,
  });

  factory PrediccionML.fromJson(Map<String, dynamic> json) {
    return PrediccionML(
      nivelRiesgo: json['nivel_riesgo'] ?? 'Desconocido',
      codigoRiesgo: json['codigo_riesgo'] ?? -1,
      probabilidades: (json['probabilidades'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, (value ?? 0).toDouble()),
      ),
    );
  }
}

class EvaluacionPrediccionResponse {
  final double imc;
  final String resultadoOms;
  final String resultadoFrisancho;
  final PrediccionML prediccionML;

  EvaluacionPrediccionResponse({
    required this.imc,
    required this.resultadoOms,
    required this.resultadoFrisancho,
    required this.prediccionML,
  });

  factory EvaluacionPrediccionResponse.fromJson(Map<String, dynamic> json) {
    return EvaluacionPrediccionResponse(
      imc: (json['imc'] ?? 0).toDouble(),
      resultadoOms: json['resultado_oms'] ?? '',
      resultadoFrisancho: json['resultado_frisancho'] ?? '',
      prediccionML: PrediccionML.fromJson(json['prediccion_ml'] ?? {}),
    );
  }
}