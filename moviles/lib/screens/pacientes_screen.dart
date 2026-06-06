import 'package:flutter/material.dart';
import '../services/pacientes_service.dart';
import '../models/paciente_model.dart';

class PacientesScreen extends StatefulWidget {
  const PacientesScreen({super.key});

  @override
  State<PacientesScreen> createState() => _PacientesScreenState();
}

class _PacientesScreenState extends State<PacientesScreen> {
  final _service = PacientesService();
  List<PacienteModel> _pacientes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarPacientes();
  }

  Future<void> _cargarPacientes() async {
    try {
      setState(() { _isLoading = true; _error = null; });
      final data = await _service.getPacientes();
      setState(() { _pacientes = data; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _showAddPacienteDialog([PacienteModel? paciente]) async {
    final nombreCtrl = TextEditingController(text: paciente?.nombre ?? '');
    final edadCtrl = TextEditingController(text: paciente?.edad.toString() ?? '');
    final diagCtrl = TextEditingController(text: paciente?.diagnostico ?? '');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paciente == null ? 'Agregar Nuevo Paciente' : 'Editar Paciente'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre completo', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: edadCtrl,
                decoration: const InputDecoration(labelText: 'Edad', border: OutlineInputBorder()),
                keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              TextField(controller: diagCtrl,
                decoration: const InputDecoration(labelText: 'Diagnóstico', border: OutlineInputBorder())),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800),
            onPressed: () async {
              Navigator.pop(context);
              try {
                if (paciente == null) {
                  await _service.crearPaciente(
                    nombreCtrl.text, int.parse(edadCtrl.text), diagCtrl.text);
                } else {
                  await _service.actualizarPaciente(
                    paciente.id, nombreCtrl.text, int.parse(edadCtrl.text), diagCtrl.text);
                }
                _cargarPacientes();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarPaciente(PacienteModel paciente) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar paciente'),
        content: Text('¿Seguro que deseas eliminar a ${paciente.nombre}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await _service.eliminarPaciente(paciente.id);
      _cargarPacientes();
    }
  }

  void _showPacienteDetail(PacienteModel paciente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paciente.nombre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edad: ${paciente.edad} años'),
            const SizedBox(height: 8),
            Text('Diagnóstico: ${paciente.diagnostico ?? "Sin diagnóstico"}'),
            const SizedBox(height: 8),
            Text('Última visita: ${paciente.ultimaVisita}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800),
            onPressed: () { Navigator.pop(context); _showAddPacienteDialog(paciente); },
            child: const Text('Editar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes Pediátricos'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarPacientes),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => _showAddPacienteDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo Paciente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Error: $_error', style: const TextStyle(color: Colors.red)),
                          ElevatedButton(onPressed: _cargarPacientes, child: const Text('Reintentar')),
                        ],
                      ))
                    : _pacientes.isEmpty
                        ? const Center(child: Text('No hay pacientes registrados'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _pacientes.length,
                            itemBuilder: (context, index) {
                              final paciente = _pacientes[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(12),
                                  leading: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.blue.shade100,
                                    child: Text(paciente.nombre[0],
                                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade800)),
                                  ),
                                  title: Text(paciente.nombre,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text('Edad: ${paciente.edad} años'),
                                      Text('Diagnóstico: ${paciente.diagnostico ?? "Sin diagnóstico"}'),
                                      Text('Última visita: ${paciente.ultimaVisita}',
                                        style: const TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                  trailing: PopupMenuButton(
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(value: 'editar', child: Text('Editar')),
                                      const PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
                                    ],
                                    onSelected: (value) {
                                      if (value == 'editar') _showAddPacienteDialog(paciente);
                                      if (value == 'eliminar') _eliminarPaciente(paciente);
                                    },
                                  ),
                                  onTap: () => _showPacienteDetail(paciente),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPacienteDialog(),
        backgroundColor: Colors.blue.shade800,
        child: const Icon(Icons.add),
      ),
    );
  }
}