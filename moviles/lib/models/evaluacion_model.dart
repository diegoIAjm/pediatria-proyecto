class EvaluacionModel {
  final int id;
  final int pacienteId;
  final int edad;
  final String genero;
  final double? peso;
  final double? talla;
  final double? imc;
  final String? resultadoOms;
  final String? resultadoFrisancho;
  final DateTime createdAt;

  final double? perimetroBraquial;
  final double? perimetroCintura;
  final double? pliegueTricipital;
  final double? circunferenciaMuscularBrazo;
  final double? areaMuscularBrazo;
  final double? areaGrasaBrazo;

  EvaluacionModel({
    required this.id,
    required this.pacienteId,
    required this.edad,
    required this.genero,
    required this.peso,
    required this.talla,
    required this.imc,
    required this.resultadoOms,
    required this.resultadoFrisancho,
    required this.createdAt,
    this.perimetroBraquial,
    this.perimetroCintura,
    this.pliegueTricipital,
    this.circunferenciaMuscularBrazo,
    this.areaMuscularBrazo,
    this.areaGrasaBrazo,
  });

factory EvaluacionModel.fromJson(Map<String, dynamic> json) {
  return EvaluacionModel(
    id: json['id'] ?? 0,
    pacienteId: json['paciente_id'] ?? 0,
    edad: json['edad'] ?? 0,
    genero: json['genero'] ?? '',
    peso: (json['peso'] as num?)?.toDouble() ?? 0.0,
    talla: (json['talla'] as num?)?.toDouble() ?? 0.0,
    imc: (json['imc'] as num?)?.toDouble() ?? 0.0,
    resultadoOms: json['resultado_oms'] ?? '',
    resultadoFrisancho: json['resultado_frisancho'] ?? '',
    createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : DateTime.now(),
    perimetroBraquial: (json['perimetro_braquial'] as num?)?.toDouble() ?? 0.0,
    perimetroCintura: (json['perimetro_cintura'] as num?)?.toDouble() ?? 0.0,
    pliegueTricipital: (json['pliegue_tricipital'] as num?)?.toDouble() ?? 0.0,
    circunferenciaMuscularBrazo: (json['circunferencia_muscular_brazo'] as num?)?.toDouble() ?? 0.0,
    areaMuscularBrazo: (json['area_muscular_brazo'] as num?)?.toDouble() ?? 0.0,
    areaGrasaBrazo: (json['area_grasa_brazo'] as num?)?.toDouble() ?? 0.0,
  );
}
}