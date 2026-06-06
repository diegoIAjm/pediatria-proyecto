import 'package:flutter/material.dart';
import '../services/pacientes_service.dart';
import '../services/evaluacion_service.dart';
import '../models/paciente_model.dart';
import '../models/evaluacion_model.dart';


class EvaluacionNutricionalScreen extends StatefulWidget {
  @override
  _EvaluacionNutricionalScreenState createState() => _EvaluacionNutricionalScreenState();
}

class _EvaluacionNutricionalScreenState extends State<EvaluacionNutricionalScreen> {
  final PacientesService _pacientesService = PacientesService();
  final EvaluacionService _evaluacionService = EvaluacionService();
  
  List<PacienteModel> _pacientes = [];
  PacienteModel? _pacienteSeleccionado;
  List<EvaluacionModel> _evaluaciones = [];
  
  bool _cargandoPacientes = true;
  bool _cargandoEvaluaciones = false;
  bool _prediciendoGeneral = false;
  
  // Resultado global del paciente
  Map<String, dynamic>? _resultadoGlobal;
  List<Map<String, dynamic>>? _tendenciaResultados;

  @override
  void initState() {
    super.initState();
    _cargarPacientes();
  }

  Future<void> _cargarPacientes() async {
    try {
      final pacientes = await _pacientesService.getPacientes();
      setState(() {
        _pacientes = pacientes;
        _cargandoPacientes = false;
      });
    } catch (e) {
      setState(() {
        _cargandoPacientes = false;
      });
      _mostrarError('Error al cargar pacientes: $e');
    }
  }

  Future<void> _cargarEvaluaciones(int pacienteId) async {
    setState(() {
      _cargandoEvaluaciones = true;
      _evaluaciones = [];
      _resultadoGlobal = null;
      _tendenciaResultados = null;
    });

    try {
      final evaluaciones = await _evaluacionService.getEvaluacionesByPaciente(pacienteId);
      setState(() {
        _evaluaciones = evaluaciones;
        _cargandoEvaluaciones = false;
      });
    } catch (e) {
      setState(() {
        _cargandoEvaluaciones = false;
      });
      _mostrarError('Error al cargar evaluaciones: $e');
    }
  }
  
  Future<void> _predecirPaciente() async {
    if (_pacienteSeleccionado == null) {
      _mostrarError('Seleccione un paciente primero');
      return;
    }
    
    if (_evaluaciones.isEmpty) {
      _mostrarError('No hay evaluaciones para este paciente');
      return;
    }
    
    setState(() {
      _prediciendoGeneral = true;
      _resultadoGlobal = null;
    });
    
    try {
      // Predecir cada evaluación para ver tendencia
      List<Map<String, dynamic>> resultadosEvals = [];
      
      for (var eval in _evaluaciones) {
        final resultado = await _evaluacionService.predecirConDatosEvaluacion(eval);
        resultadosEvals.add({
          'fecha': eval.createdAt,
          'imc': eval.imc,
          'nivel_riesgo': resultado.prediccionML.nivelRiesgo,
          'codigo_riesgo': resultado.prediccionML.codigoRiesgo,
          'probabilidades': resultado.prediccionML.probabilidades
        });
      }
      
      // Calcular resultado general (usando la evaluación más reciente)
      final ultimaEval = _evaluaciones.first;
      final resultadoGeneral = await _evaluacionService.predecirConDatosEvaluacion(ultimaEval);
      
      // Calcular tendencia
      String tendencia = "Sin datos suficientes";
      if (resultadosEvals.length >= 2) {
        int primerRiesgo = resultadosEvals.last['codigo_riesgo'];
        int ultimoRiesgo = resultadosEvals.first['codigo_riesgo'];
        
        if (ultimoRiesgo > primerRiesgo) {
          tendencia = "⚠️ Empeorando";
        } else if (ultimoRiesgo < primerRiesgo) {
          tendencia = "✅ Mejorando";
        } else {
          tendencia = "📊 Estable";
        }
      }
      
      setState(() {
        _resultadoGlobal = {
          'prediccion': resultadoGeneral.prediccionML.nivelRiesgo,
          'codigo': resultadoGeneral.prediccionML.codigoRiesgo,
          'probabilidades': resultadoGeneral.prediccionML.probabilidades,
          'tendencia': tendencia,
          'total_evaluaciones': _evaluaciones.length,
          'imc_actual': ultimaEval.imc?.toStringAsFixed(1),
          'resultado_oms': ultimaEval.resultadoOms
        };
        _tendenciaResultados = resultadosEvals.reversed.toList();
        _prediciendoGeneral = false;
      });
      
    } catch (e) {
      setState(() {
        _prediciendoGeneral = false;
      });
      _mostrarError('Error al predecir: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Color _getColorPorRiesgo(String? riesgo) {
    if (riesgo == 'Bajo Riesgo') return Colors.green;
    if (riesgo == 'Riesgo Moderado') return Colors.orange;
    if (riesgo == 'Alto Riesgo') return Colors.red;
    return Colors.grey;
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Evaluación Nutricional'),
        backgroundColor: Colors.blue,
        actions: [
          if (_pacienteSeleccionado != null && _evaluaciones.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: IconButton(
                icon: Icon(Icons.analytics),
                onPressed: _prediciendoGeneral ? null : _predecirPaciente,
              ),
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: _cargandoPacientes
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  DropdownButtonFormField<PacienteModel>(
                    decoration: InputDecoration(
                      labelText: 'Seleccionar Paciente',
                      border: OutlineInputBorder(),
                    ),
                    value: _pacienteSeleccionado,
                    items: _pacientes.map((p) {
                      return DropdownMenuItem(
                        value: p,
                        child: Text('${p.nombre} - ${p.edad} años'),
                      );
                    }).toList(),
                    onChanged: (p) {
                      setState(() {
                        _pacienteSeleccionado = p;
                        _resultadoGlobal = null;
                        _tendenciaResultados = null;
                      });
                      if (p != null) {
                        _cargarEvaluaciones(p.id);
                      }
                    },
                  ),
                  SizedBox(height: 20),
                  
                  // Botón de predicción global
                  if (_pacienteSeleccionado != null && _evaluaciones.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: _prediciendoGeneral ? null : _predecirPaciente,
                      icon: _prediciendoGeneral 
                          ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(Icons.analytics),
                      label: Text(_prediciendoGeneral ? 'Prediciendo...' : 'Predecir Riesgo Global'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50),
                      ),
                    ),
                  
                  // Resultado global
                  if (_resultadoGlobal != null) ...[
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getColorPorRiesgo(_resultadoGlobal!['prediccion']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getColorPorRiesgo(_resultadoGlobal!['prediccion']).withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.medical_information, size: 24, color: _getColorPorRiesgo(_resultadoGlobal!['prediccion'])),
                              SizedBox(width: 10),
                              Text(
                                'Resultado Global',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(
                            _resultadoGlobal!['prediccion'],
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: _getColorPorRiesgo(_resultadoGlobal!['prediccion']),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text('📊 IMC actual: ${_resultadoGlobal!['imc_actual']}'),
                          Text('📋 OMS: ${_resultadoGlobal!['resultado_oms']}'),
                          Text('📈 Tendencia: ${_resultadoGlobal!['tendencia']}'),
                          Text('📅 Total evaluaciones: ${_resultadoGlobal!['total_evaluaciones']}'),
                          SizedBox(height: 10),
                          Text('Probabilidades:', style: TextStyle(fontWeight: FontWeight.bold)),
                          ...(_resultadoGlobal!['probabilidades'] as Map<String, double>).entries.map((e) {
                            return Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text('${e.key}: ${e.value.toStringAsFixed(1)}%'),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                  
                  // Título del historial
                  if (_pacienteSeleccionado != null && _evaluaciones.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Historial de Evaluaciones',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  
                  // Lista de evaluaciones (solo historial, sin botones de predicción)
                  Expanded(
                    child: _cargandoEvaluaciones
                        ? Center(child: CircularProgressIndicator())
                        : _evaluaciones.isEmpty
                            ? Center(child: Text('No hay evaluaciones registradas para este paciente'))
                            : ListView.builder(
                                itemCount: _evaluaciones.length,
                                itemBuilder: (context, index) {
                                  final eval = _evaluaciones[index];
                                  final tendenciaEval = _tendenciaResultados != null && index < _tendenciaResultados!.length
                                      ? _tendenciaResultados![index]['nivel_riesgo']
                                      : null;
                                  
                                  return Card(
                                    margin: EdgeInsets.only(bottom: 10),
                                    elevation: 2,
                                    child: Padding(
                                      padding: EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '📅 ${_formatearFecha(eval.createdAt)}',
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                              if (tendenciaEval != null)
                                                Container(
                                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: _getColorPorRiesgo(tendenciaEval).withOpacity(0.2),
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Text(
                                                    tendenciaEval,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: _getColorPorRiesgo(tendenciaEval),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          Divider(height: 20),
                                          Row(
                                            children: [
                                              Expanded(child: Text('⚖️ Peso: ${eval.peso?.toStringAsFixed(1) ?? "-"} kg', style: TextStyle(fontSize: 13))),
                                              Expanded(child: Text('📏 Talla: ${eval.talla?.toStringAsFixed(1) ?? "-"} cm', style: TextStyle(fontSize: 13))),
                                              Expanded(child: Text('📊 IMC: ${eval.imc?.toStringAsFixed(2) ?? "-"}', style: TextStyle(fontSize: 13))),
                                            ],
                                          ),
                                          SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Expanded(child: Text('💪 PB: ${eval.perimetroBraquial?.toStringAsFixed(1) ?? "-"} cm', style: TextStyle(fontSize: 13))),
                                              Expanded(child: Text('📐 PC: ${eval.perimetroCintura?.toStringAsFixed(1) ?? "-"} cm', style: TextStyle(fontSize: 13))),
                                              Expanded(child: Text('🔍 PT: ${eval.pliegueTricipital?.toStringAsFixed(1) ?? "-"} mm', style: TextStyle(fontSize: 13))),
                                            ],
                                          ),
                                          SizedBox(height: 8),
                                          Text('📋 OMS: ${eval.resultadoOms ?? "-"}', style: TextStyle(fontSize: 13)),
                                          Text('📋 Frisancho: ${eval.resultadoFrisancho ?? "-"}', style: TextStyle(fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
      ),
    );
  }
}