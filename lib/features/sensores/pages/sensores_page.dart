import 'package:flutter/material.dart';

import 'package:sensors_plus/sensors_plus.dart';

import '../../../services/sensor_service.dart';

class SensoresPage extends StatefulWidget {
  const SensoresPage({super.key});

  @override
  State<SensoresPage> createState() => _SensoresPageState();
}

class _SensoresPageState extends State<SensoresPage> {
  final SensorService _sensorService = SensorService();

  String acelerometro = 'Esperando datos...';

  String giroscopio = 'Esperando datos...';

  String luz = 'Esperando datos...';

  String brujula = 'Esperando datos...';

  String ubicacion = 'Sin datos';

  String bateria = 'Consultando...';

  @override
  void initState() {
    super.initState();

    _iniciarSensores();
  }

  void _iniciarSensores() {
    // Acelerómetro

    _sensorService.acelerometro().listen((AccelerometerEvent event) {
      setState(() {
        acelerometro =
            'X: ${event.x.toStringAsFixed(2)}\n'
            'Y: ${event.y.toStringAsFixed(2)}\n'
            'Z: ${event.z.toStringAsFixed(2)}';
      });
    });

    // Giroscopio

    _sensorService.giroscopio().listen((GyroscopeEvent event) {
      setState(() {
        giroscopio =
            'X: ${event.x.toStringAsFixed(2)}\n'
            'Y: ${event.y.toStringAsFixed(2)}\n'
            'Z: ${event.z.toStringAsFixed(2)}';
      });
    });

    // Luz

    _sensorService.sensorLuz().listen((valor) {
      setState(() {
        luz = '$valor lux';
      });
    });

    // Brújula

    _sensorService.brujula().listen((valor) {
      setState(() {
        brujula = valor == null
            ? 'No disponible'
            : '${valor.toStringAsFixed(2)}°';
      });
    });

    // GPS

    _cargarUbicacion();

    // Batería

    _cargarBateria();
  }

  Future<void> _cargarUbicacion() async {
    final posicion = await _sensorService.obtenerUbicacion();

    if (posicion == null) {
      setState(() {
        ubicacion = 'Sin permiso';
      });

      return;
    }

    setState(() {
      ubicacion =
          'Lat: ${posicion.latitude}\n'
          'Lng: ${posicion.longitude}';
    });
  }

  Future<void> _cargarBateria() async {
    final nivel = await _sensorService.nivelBateria();

    final estado = await _sensorService.estadoBateria();

    setState(() {
      bateria =
          '$nivel%\n'
          '${estado.name}';
    });
  }

  Widget _tarjetaSensor(String titulo, IconData icono, String informacion) {
    return Card(
      elevation: 0,

      margin: const EdgeInsets.only(bottom: 15),

      child: ListTile(
        leading: Icon(icono, size: 35),

        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Text(informacion),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          _tarjetaSensor('Acelerómetro', Icons.screen_rotation, acelerometro),

          _tarjetaSensor('Giroscopio', Icons.rotate_90_degrees_ccw, giroscopio),

          _tarjetaSensor('Sensor de luz', Icons.light_mode, luz),

          _tarjetaSensor('Brújula', Icons.explore, brujula),

          _tarjetaSensor('Ubicación GPS', Icons.location_on, ubicacion),

          _tarjetaSensor('Batería', Icons.battery_full, bateria),
        ],
      ),
    );
  }
}
