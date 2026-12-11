class GastoDetalleModel {
  final int id;
  final int gastoId;
  final int usuarioId;
  final double montoAsignado;
  final bool pagado;
  final String? fechaPago;

  final String nombreUsuario;
  final String apellidoUsuario;

  const GastoDetalleModel({
    required this.id,
    required this.gastoId,
    required this.usuarioId,
    required this.montoAsignado,
    required this.pagado,
    this.fechaPago,
    required this.nombreUsuario,
    required this.apellidoUsuario,
  });

  factory GastoDetalleModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final usuario = json['usuario'];

    String nombre = '';
    String apellido = '';

    if (usuario is Map<String, dynamic>) {
      nombre = usuario['nombre']?.toString() ?? '';
      apellido = usuario['apellido']?.toString() ?? '';
    }

    return GastoDetalleModel(
      id: _convertirEntero(json['id']),
      gastoId: _convertirEntero(json['gasto_id']),
      usuarioId: _convertirEntero(json['usuario_id']),
      montoAsignado: _convertirDouble(
        json['monto_asignado'],
      ),
      pagado: _convertirBooleano(json['pagado']),
      fechaPago: json['fecha_pago']?.toString(),
      nombreUsuario: nombre,
      apellidoUsuario: apellido,
    );
  }

  String get nombreCompleto {
    final nombre = nombreUsuario.trim();
    final apellido = apellidoUsuario.trim();

    if (nombre.isEmpty && apellido.isEmpty) {
      return 'Usuario';
    }

    return '$nombre $apellido'.trim();
  }

  static int _convertirEntero(dynamic valor) {
    if (valor is int) return valor;

    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  static double _convertirDouble(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor?.toString() ?? '') ?? 0;
  }

  static bool _convertirBooleano(dynamic valor) {
    if (valor is bool) return valor;

    if (valor is num) {
      return valor == 1;
    }

    final texto = valor?.toString().toLowerCase();

    return texto == 'true' || texto == '1';
  }
}