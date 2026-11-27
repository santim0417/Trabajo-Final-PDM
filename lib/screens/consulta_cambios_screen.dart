import 'package:flutter/material.dart';
import '../models/moneda.dart';
import '../models/cambio_moneda.dart';
import '../services/moneda_service.dart';

class ConsultaCambiosScreen extends StatefulWidget {
  final String token;

  const ConsultaCambiosScreen({super.key, required this.token});

  @override
  State<ConsultaCambiosScreen> createState() => _ConsultaCambiosScreenState();
}

class _ConsultaCambiosScreenState extends State<ConsultaCambiosScreen> {
  final MonedaService _monedaService = MonedaService();
  final TextEditingController _desdeController =
      TextEditingController(text: '2025-01-01');
  final TextEditingController _hastaController =
      TextEditingController(text: '2025-01-31');

  List<Moneda> _monedas = [];
  Moneda? _monedaSeleccionada;
  List<CambioMoneda> _cambios = [];

  bool _cargandoMonedas = true;
  bool _consultandoCambios = false;

  @override
  void initState() {
    super.initState();
    _cargarMonedas();
  }

  Future<void> _cargarMonedas() async {
    setState(() {
      _cargandoMonedas = true;
    });

    try {
      final lista = await _monedaService.listarMonedas(widget.token);
      if (!mounted) return;
      setState(() {
        _monedas = lista;
        if (_monedas.isNotEmpty) {
          _monedaSeleccionada = _monedas.first;
        }
      });
    } catch (e) {
      if (!mounted) return;
      _mostrarMensaje(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _cargandoMonedas = false;
        });
      }
    }
  }

  Future<void> _seleccionarFecha(TextEditingController controller) async {
    DateTime inicial = DateTime.tryParse(controller.text.trim()) ?? DateTime(2025, 1, 1);
    final DateTime? elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null) {
      final y = elegida.year.toString().padLeft(4, '0');
      final m = elegida.month.toString().padLeft(2, '0');
      final d = elegida.day.toString().padLeft(2, '0');
      controller.text = '$y-$m-$d';
    }
  }

  Future<void> _consultarCambios() async {
    if (_monedaSeleccionada == null) {
      _mostrarMensaje('Seleccione una moneda primero.');
      return;
    }

    final desde = _desdeController.text.trim();
    final hasta = _hastaController.text.trim();

    if (desde.isEmpty || hasta.isEmpty) {
      _mostrarMensaje('Ingrese las fechas Desde y Hasta en formato YYYY-MM-DD.');
      return;
    }

    setState(() {
      _consultandoCambios = true;
    });

    try {
      final resultados = await _monedaService.listarCambiosPorPeriodo(
        token: widget.token,
        idMoneda: _monedaSeleccionada!.id,
        desde: desde,
        hasta: hasta,
      );

      if (!mounted) return;
      setState(() {
        _cambios = resultados;
      });

      if (resultados.isEmpty) {
        _mostrarMensaje('No se encontraron registros en el rango seleccionado.');
      }
    } catch (e) {
      if (!mounted) return;
      _mostrarMensaje(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _consultandoCambios = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  void dispose() {
    _desdeController.dispose();
    _hastaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de Cambios de Moneda'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _cargandoMonedas
                ? const LinearProgressIndicator()
                : InputDecorator(
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 4.0),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Moneda>(
                        value: _monedaSeleccionada,
                        isExpanded: true,
                        hint: const Text('Seleccione una moneda'),
                        items: _monedas.map((moneda) {
                          return DropdownMenuItem<Moneda>(
                            value: moneda,
                            child: Text(
                              moneda.nombre,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (Moneda? nuevaMoneda) {
                          setState(() {
                            _monedaSeleccionada = nuevaMoneda;
                          });
                        },
                      ),
                    ),
                  ),
            const SizedBox(height: 16),
            TextField(
              controller: _desdeController,
              decoration: InputDecoration(
                labelText: 'Desde (YYYY-MM-DD)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _seleccionarFecha(_desdeController),
                ),
              ),
              keyboardType: TextInputType.datetime,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hastaController,
              decoration: InputDecoration(
                labelText: 'Hasta (YYYY-MM-DD)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _seleccionarFecha(_hastaController),
                ),
              ),
              keyboardType: TextInputType.datetime,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _consultandoCambios ? null : _consultarCambios,
              child: _consultandoCambios
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Consultar Cambios'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _cambios.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final cambio = _cambios[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha: ${cambio.fecha}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Valor: ${cambio.valor}',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14,
                          ),
                        ),
                      ],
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
