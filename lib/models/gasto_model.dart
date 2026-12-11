import 'gasto_detalle_model.dart';

class GastoModel {
  final int id;
  final int circuloId;
  final int? eventoId;
  final int usuarioPagadorId;

  final double montoTotal;
  final String descripcion;

  final String nombrePagador;
  final String apellidoPagador;

  final String? createdAt;
  final String? updatedAt;

  final List<GastoDetalleModel> detalles;

  const GastoModel({
    required this.id,
    required this.circuloId,
    this.eventoId,
    required this.usuarioPagadorId,
    required this.montoTotal,
    required this.descripcion,
    required this.nombrePagador,
    required this.apellidoPagador,
    this.createdAt,
    this.updatedAt,
    required this.detalles,
  });

  factory GastoModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final pagador = json['pagador'];

    String nombre = '';
    String apellido = '';

    if (pagador is Map<String, dynamic>) {
      nombre = pagador['nombre']?.toString() ?? '';
      apellido = pagador['apellido']?.toString() ?? '';
    }

    final detallesJson = json['detalles'];

    final List<GastoDetalleModel> detalles = [];

    if (detallesJson is List) {
      for (final item in detallesJson) {
        if (item is Map<String, dynamic>) {
          detalles.add(
            GastoDetalleModel.fromJson(item),
          );
        }
      }
    }

    return GastoModel(
      id: _convertirEntero(json['id']),
      circuloId: _convertirEntero(json['circulo_id']),
      eventoId: _convertirEnteroNullable(
        json['evento_id'],
      ),
      usuarioPagadorId: _convertirEntero(
        json['usuario_pagador_id'],
      ),
      montoTotal: _convertirDouble(
        json['monto_total'],
      ),
      descripcion:
          json['descripcion']?.toString() ?? '',
      nombrePagador: nombre,
      apellidoPagador: apellido,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      detalles: detalles,
    );
  }

  String get nombreCompletoPagador {
    final nombre = nombrePagador.trim();
    final apellido = apellidoPagador.trim();

    if (nombre.isEmpty && apellido.isEmpty) {
      return 'Usuario';
    }

    return '$nombre $apellido'.trim();
  }

  double get totalPagado {
    return detalles
        .where((detalle) => detalle.pagado)
        .fold(
          0,
          (total, detalle) =>
              total + detalle.montoAsignado,
        );
  }

  double get totalPendiente {
    return detalles
        .where((detalle) => !detalle.pagado)
        .fold(
          0,
          (total, detalle) =>
              total + detalle.montoAsignado,
        );
  }

  int get cantidadPagados {
    return detalles
        .where((detalle) => detalle.pagado)
        .length;
  }

  int get cantidadPendientes {
    return detalles
        .where((detalle) => !detalle.pagado)
        .length;
  }

  static int _convertirEntero(dynamic valor) {
    if (valor is int) return valor;

    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  static int? _convertirEnteroNullable(dynamic valor) {
    if (valor == null) return null;

    if (valor is int) return valor;

    return int.tryParse(valor.toString());
  }

  static double _convertirDouble(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor?.toString() ?? '') ?? 0;
  }
}