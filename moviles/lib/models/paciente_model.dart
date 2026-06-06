class PacienteModel {
  final int id;
  final String nombre;
  final int edad;
  final String? diagnostico;
  final String ultimaVisita;
  final int creadoPor;

  PacienteModel({
    required this.id,
    required this.nombre,
    required this.edad,
    this.diagnostico,
    required this.ultimaVisita,
    required this.creadoPor,
  });

  factory PacienteModel.fromJson(Map<String, dynamic> json) {
    return PacienteModel(
      id: json['id'],
      nombre: json['nombre'],
      edad: json['edad'],
      diagnostico: json['diagnostico'],
      ultimaVisita: json['ultima_visita']?.toString().substring(0, 10) ?? '',
      creadoPor: json['creado_por'] ?? 0,
    );
  }
}