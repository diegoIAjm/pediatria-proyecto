import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/session_manager.dart';
import 'home_screen.dart';
import 'pacientes_screen.dart';
import 'usuarios_screen.dart';
import 'evaluacion_nutricional_screen.dart';
import 'chat_screen.dart';
import 'reportes_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  int _hoveredIndex = -1;
  UserModel? _currentUser;
  final _authService = AuthService();
  bool _logoutHovered = false;

  // Paleta azul
  static const Color _navy = Color(0xFF0D1B3E);
  static const Color _blue = Color(0xFF1565C0);
  static const Color _blueMid = Color(0xFF1A4A8A);
  static const Color _blueBright = Color(0xFF2979FF);
  static const Color _cyanAccent = Color(0xFF00B8D9);
  static const Color _white = Colors.white;
  static const Color _contentBg = Color(0xFFF0F4F8);

  final List<_NavItem> _navItems = [
    _NavItem(Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    _NavItem(Icons.people_outline, Icons.people_rounded, 'Pacientes'),
    _NavItem(
      Icons.monitor_weight_outlined,
      Icons.monitor_weight_rounded,
      'Evaluación Nutricional',
    ),
    _NavItem(
      Icons.manage_accounts_outlined,
      Icons.manage_accounts_rounded,
      'Usuarios',
    ),
    _NavItem(Icons.smart_toy_outlined, Icons.smart_toy_rounded, 'Asistente IA'),
    _NavItem(Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Reportes'),
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await SessionManager.getUser();
    setState(() => _currentUser = user);
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  void _onNavigateFromHome(int targetIndex) {
    setState(() {
      _selectedIndex = targetIndex;
    });
  }

  Widget _getScreen(int index) {
  switch (index) {
    case 0:
      return HomeScreen(onNavigate: _onNavigateFromHome); 
    case 1:
      return const PacientesScreen();
    case 2:
      return  EvaluacionNutricionalScreen();
    case 3:
      return const UsuariosScreen();
    case 4:
      return const ChatScreen();
    case 5:
      return const ReportesScreen();
    default:
      return const HomeContent();
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Container(
              color: _contentBg,
              child: _getScreen(_selectedIndex),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 265,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_navy, Color(0xFF102A5A), _blueMid, Color(0xFF1A5C8A)],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildLogo(),
          _buildUserProfile(),
          const SizedBox(height: 8),
          _buildDivider(),
          const SizedBox(height: 8),
          Expanded(child: _buildNavItems()),
          _buildDivider(),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_cyanAccent, _blueBright],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: _cyanAccent.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_hospital_rounded,
              color: _white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pediatría',
                style: TextStyle(
                  color: _white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                'Ullama',
                style: TextStyle(
                  color: _cyanAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfile() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_cyanAccent, _blueBright],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _cyanAccent.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.person_rounded, color: _white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentUser?.nombre ?? 'Usuario',
                  style: const TextStyle(
                    color: _white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _cyanAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _cyanAccent.withOpacity(0.4)),
                  ),
                  child: Text(
                    _currentUser?.rol ?? '',
                    style: const TextStyle(
                      color: _cyanAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withOpacity(0.15),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildNavItems() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemCount: _navItems.length,
      itemBuilder: (context, index) {
        final item = _navItems[index];
        final isActive = _selectedIndex == index;
        final isHovered = _hoveredIndex == index;

        return MouseRegion(
          onEnter: (_) => setState(() => _hoveredIndex = index),
          onExit: (_) => setState(() => _hoveredIndex = -1),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => setState(() => _selectedIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withOpacity(0.18)
                    : isHovered
                    ? Colors.white.withOpacity(0.09)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive
                      ? _cyanAccent.withOpacity(0.5)
                      : Colors.transparent,
                  width: 1,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: _cyanAccent.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      isActive || isHovered ? item.iconActive : item.icon,
                      key: ValueKey(isActive || isHovered),
                      color: isActive
                          ? _cyanAccent
                          : isHovered
                          ? Colors.white.withOpacity(0.9)
                          : Colors.white.withOpacity(0.55),
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        color: isActive
                            ? _white
                            : isHovered
                            ? Colors.white.withOpacity(0.95)
                            : Colors.white.withOpacity(0.6),
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w400,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  if (isActive)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: _cyanAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.all(14),
      child: MouseRegion(
        onEnter: (_) => setState(() => _logoutHovered = true),
        onExit: (_) => setState(() => _logoutHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _handleLogout,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: _logoutHovered
                  ? Colors.red.withOpacity(0.2)
                  : Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _logoutHovered
                    ? Colors.red.withOpacity(0.6)
                    : Colors.red.withOpacity(0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.logout_rounded,
                  color: _logoutHovered
                      ? Colors.red.shade300
                      : Colors.red.withOpacity(0.7),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Cerrar Sesión',
                  style: TextStyle(
                    color: _logoutHovered
                        ? Colors.red.shade300
                        : Colors.red.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData iconActive;
  final String label;
  _NavItem(this.icon, this.iconActive, this.label);
}
