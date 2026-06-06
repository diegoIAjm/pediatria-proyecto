class DashboardModel {
  final int totalPacientes;
  final int totalConsultas;
  final int consultasPendientes;

  DashboardModel({
    required this.totalPacientes,
    required this.totalConsultas,
    required this.consultasPendientes,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      totalPacientes: json['total_pacientes'] ?? 0,
      totalConsultas: json['total_consultas'] ?? 0,
      consultasPendientes: json['consultas_pendientes'] ?? 0,
    );
  }
}