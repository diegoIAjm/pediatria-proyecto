import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/dashboard_service.dart';
import '../models/dashboard_model.dart';
import '../utils/session_manager.dart';
import '../models/user_model.dart';
import 'pacientes_screen.dart';
import 'evaluacion_nutricional_screen.dart';
import 'reportes_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int screenIndex)? onNavigate;
  const HomeScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) => HomeContent(onNavigate: onNavigate);
}

class HomeContent extends StatefulWidget {
  final void Function(int screenIndex)? onNavigate;
  const HomeContent({super.key, this.onNavigate});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final _dashboardService = DashboardService();
  DashboardModel? _stats;
  UserModel? _currentUser;
  bool _isLoading = true;

  static const Color _blue = Color(0xFF1565C0);
  static const Color _green = Color(0xFF00897B);
  static const Color _orange = Color(0xFFF57C00);
  static const Color _purple = Color(0xFF7B1FA2); // para reportes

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
    final hora = DateTime.now().hour;
    final saludo = hora < 12
        ? 'Buenos días'
        : hora < 18
        ? 'Buenas tardes'
        : 'Buenas noches';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0F4FA), Color(0xFFE9EEF5)],
        ),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : SafeArea(
              child: SingleChildScrollView(
                physics:
                    const NeverScrollableScrollPhysics(), // Evita scroll innecesario
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header más compacto
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                saludo,
                                style: const TextStyle(
                                  color: Color(0xFF607D8B),
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _currentUser?.nombre ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF1A237E),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: _blue.withOpacity(0.2)),
                              boxShadow: [
                                BoxShadow(
                                  color: _blue.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  color: Colors.green.shade400,
                                  size: 8,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'Sistema activo',
                                  style: TextStyle(
                                    color: _blue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Botones rápidos con colores vivos y gradientes
                      _buildQuickAccessButtons(),
                      const SizedBox(height: 20),

                      // Tarjetas de estadísticas más compactas y legibles
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Pacientes',
                              '${_stats?.totalPacientes ?? 0}',
                              Icons.people_alt_outlined,
                              _blue,
                              const Color(0xFFE8EFF8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Consultas',
                              '${_stats?.totalConsultas ?? 0}',
                              Icons.assignment_outlined,
                              _green,
                              const Color(0xFFE0F2F1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Pendientes',
                              '${_stats?.consultasPendientes ?? 0}',
                              Icons.pending_actions_outlined,
                              _orange,
                              const Color(0xFFFFF0E0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Sección gráfica más compacta
                      _buildSectionTitle('Distribución de Consultas'),
                      const SizedBox(height: 12),
                      _buildPieChartCard(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildQuickAccessButtons() {
    final List<Map<String, dynamic>> buttons = [
      {
        'icon': Icons.people,
        'label': 'Pacientes',
        'color': _blue,
        'gradient': const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        ),
        'screen': PacientesScreen(),
        'navIndex': 1, // ← índice en MainLayout: 1 = Pacientes
      },
      {
        'icon': Icons.assignment,
        'label': 'Consultas',
        'color': _green,
        'gradient': const LinearGradient(
          colors: [Color(0xFF00897B), Color(0xFF4DB6AC)],
        ),
        'screen': EvaluacionNutricionalScreen(),
        'navIndex': 2, // ← índice en MainLayout: 2 = Evaluación Nutricional
      },
      {
        'icon': Icons.bar_chart,
        'label': 'Reportes',
        'color': _purple,
        'gradient': const LinearGradient(
          colors: [Color(0xFF7B1FA2), Color(0xFFAB47BC)],
        ),
        'screen': ReportesScreen(),
        'navIndex': 5, // ← índice en MainLayout: 5 = Reportes
      },
    ];

    return Row(
      children: buttons.map((btn) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _HoverButton(
              onTap: () {
                if (widget.onNavigate != null) {
                  // Usamos el índice directamente (1,2,5)
                  widget.onNavigate!(btn['navIndex'] as int);
                } else {
                  // Fallback por si no hay callback
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => btn['screen'] as Widget,
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: btn['gradient'],
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: (btn['color'] as Color).withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(btn['icon'], color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      btn['label'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: _blue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1A237E),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartCard() {
    final totalConsultas = _stats?.totalConsultas ?? 0;
    final pendientes = _stats?.consultasPendientes ?? 0;
    final completadas = totalConsultas - pendientes;
    final tieneDatos = totalConsultas > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: tieneDatos
          ? Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 160,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: completadas.toDouble(),
                            title:
                                '${((completadas / totalConsultas) * 100).toStringAsFixed(0)}%',
                            color: _green,
                            radius: 60,
                            titleStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          PieChartSectionData(
                            value: pendientes.toDouble(),
                            title:
                                '${((pendientes / totalConsultas) * 100).toStringAsFixed(0)}%',
                            color: _orange,
                            radius: 60,
                            titleStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                        sectionsSpace: 2,
                        centerSpaceRadius: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLegendItem(_green, 'Completadas', completadas),
                      const SizedBox(height: 12),
                      _buildLegendItem(_orange, 'Pendientes', pendientes),
                    ],
                  ),
                ),
              ],
            )
          : const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  'No hay consultas registradas',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            ),
    );
  }

  Widget _buildLegendItem(Color color, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF455A64),
          ),
        ),
      ],
    );
  }
}

// ================== WIDGET CON EFECTO HOVER MEJORADO ==================
class _HoverButton extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const _HoverButton({required this.onTap, required this.child});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovering ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: _isHovering
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
