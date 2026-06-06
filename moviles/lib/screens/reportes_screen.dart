import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/dashboard_model.dart';
import '../models/user_model.dart';
import '../services/dashboard_service.dart';
import '../utils/session_manager.dart';
import 'dart:typed_data';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final DashboardService _dashboardService = DashboardService();
  DashboardModel? _stats;
  UserModel? _currentUser;
  bool _isLoading = true;

  static const Color _blue = Color(0xFF1565C0);
  static const Color _green = Color(0xFF00897B);
  static const Color _orange = Color(0xFFF57C00);
  static const Color _purple = Color(0xFF7B1FA2);
  static const Color _lightBg = Color(0xFFE8EFF8);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final stats = await _dashboardService.getStats();
      final user = await SessionManager.getUser();
      setState(() {
        _stats = stats;
        _currentUser = user;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reportes del Sistema',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Tarjeta resumen de datos disponibles
                  _buildDataSummaryCard(),
                  const SizedBox(height: 24),

                  // Botones de acción
                  _buildActionButtons(),
                ],
              ),
            ),
    );
  }

  // Tarjeta que muestra los datos que irán en el reporte
  Widget _buildDataSummaryCard() {
    final completadas =
        (_stats?.totalConsultas ?? 0) - (_stats?.consultasPendientes ?? 0);
    final pendientes = _stats?.consultasPendientes ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: _blue.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insert_chart, color: _blue),
              const SizedBox(width: 8),
              Text(
                'Datos para el reporte',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _blue,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildDataRow(
            'Pacientes registrados',
            '${_stats?.totalPacientes ?? 0}',
            Icons.people,
            _blue,
          ),
          const SizedBox(height: 12),
          _buildDataRow(
            'Consultas completadas',
            '$completadas',
            Icons.check_circle,
            _green,
          ),
          const SizedBox(height: 12),
          _buildDataRow(
            'Consultas pendientes',
            '$pendientes',
            Icons.pending,
            _orange,
          ),
          const SizedBox(height: 12),
          _buildDataRow(
            'Total de consultas',
            '${_stats?.totalConsultas ?? 0}',
            Icons.assignment,
            _purple,
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(
    String titulo,
    String valor,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(fontSize: 14, color: Color(0xFF37474F)),
          ),
        ),
        Text(
          valor,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _generarYVistaPreviaPDF(),
            icon: const Icon(Icons.preview, size: 20),
            label: const Text('Vista Previa'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _descargarPDF(),
            icon: const Icon(Icons.download, size: 20),
            label: const Text('Descargar PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Obtener la imagen del logo
  Future<pw.MemoryImage?> _getLogoImage() async {
    try {
      final byteData = await rootBundle.load(
        'assets/images/logo_pediatria_ullama.png',
      );
      return pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (e) {
      // Si no existe la imagen o falla, retorna null para usar fallback
      debugPrint('Logo no encontrado: $e');
      return null;
    }
  }

  // Generar el PDF y mostrar vista previa
  Future<void> _generarYVistaPreviaPDF() async {
    try {
      final pdfBytes = await _generarPDF();
      if (!mounted) return;

      await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
    } catch (e) {
      _mostrarError('Error al generar la vista previa');
    }
  }

  // Descargar el PDF directamente
  Future<void> _descargarPDF() async {
    try {
      final pdfBytes = await _generarPDF();
      if (!mounted) return;

      await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
    } catch (e) {
      _mostrarError('Error al descargar el PDF');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  // Lógica principal de generación del PDF
  Future<Uint8List> _generarPDF() async {
    final pdf = pw.Document();
    final completadas =
        (_stats?.totalConsultas ?? 0) - (_stats?.consultasPendientes ?? 0);
    final pendientes = _stats?.consultasPendientes ?? 0;
    final fechaActual = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
    final nombreUsuario = _currentUser?.nombre ?? 'Usuario desconocido';

    // Logo: intenta cargar imagen, si no hay usa fallback
    final logoImage = await _getLogoImage();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Encabezado
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  // Logo o fallback
                  if (logoImage != null)
                    pw.Container(
                      width: 70,
                      height: 70,
                      child: pw.Image(logoImage),
                    )
                  else
                    pw.Container(
                      width: 70,
                      height: 70,
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromInt(_blue.value),
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Center(
                        child: pw.Text(
                          '🏥',
                          style: const pw.TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Pediatría Ullama',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromInt(_blue.value),
                        ),
                      ),
                      pw.Text(
                        'Sistema de Gestión Nutricional',
                        style: pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Título del reporte
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromInt(_blue.value),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    'REPORTE GENERAL DEL SISTEMA',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Detalles
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoItem('👨‍⚕️ Usuario', nombreUsuario, _blue),
                  _buildInfoItem('📅 Fecha de emisión', fechaActual, _green),
                ],
              ),
              pw.SizedBox(height: 30),

              // Resumen de actividad
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColor.fromInt(_lightBg.value),
                    width: 1,
                  ),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'RESUMEN DE ACTIVIDAD',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(_purple.value),
                      ),
                    ),
                    pw.SizedBox(height: 15),
                    _buildStatRow(
                      'Total de Pacientes',
                      '${_stats?.totalPacientes ?? 0}',
                      _blue,
                    ),
                    _buildStatRow(
                      'Consultas Completadas',
                      '$completadas',
                      _green,
                    ),
                    _buildStatRow(
                      'Consultas Pendientes',
                      '$pendientes',
                      _orange,
                    ),
                    pw.Divider(),
                    _buildStatRow(
                      'Total de Consultas',
                      '${_stats?.totalConsultas ?? 0}',
                      _purple,
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Distribución
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromInt(_lightBg.value),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Distribución de Consultas',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(_blue.value),
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      children: [
                        _buildLegendItem('Completadas', completadas, _green),
                        pw.SizedBox(width: 20),
                        _buildLegendItem('Pendientes', pendientes, _orange),
                      ],
                    ),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Reporte generado automáticamente por el sistema Pediatría Ullama',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildInfoItem(String label, String value, Color color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromInt(color.value),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildStatRow(String label, String value, Color color) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 12)),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromInt(color.value),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildLegendItem(String label, int count, Color color) {
    return pw.Row(
      children: [
        pw.Container(
          width: 12,
          height: 12,
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(color.value),
            shape: pw.BoxShape.circle,
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Text(
          '$label: $count',
          style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
        ),
      ],
    );
  }
}
