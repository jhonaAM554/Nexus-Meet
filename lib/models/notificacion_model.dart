class NotificacionModel {
  final int id;
  final int? circuloId;
  final String tipo;
  final String titulo;
  final String contenido;
  final bool leida;
  final String fecha;

  const NotificacionModel({
    required this.id,
    required this.circuloId,
    required this.tipo,
    required this.titulo,
    required this.contenido,
    required this.leida,
    required this.fecha,
  });

  factory NotificacionModel.fromJson(Map<String, dynamic> json) {
    final dynamic valorLeida = json['leida'];

    return NotificacionModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      circuloId: json['circulo_id'] == null
          ? null
          : int.tryParse(json['circulo_id'].toString()),
      tipo: json['tipo']?.toString() ?? '',
      titulo:
          json['titulo']?.toString() ?? 'Nueva notificación',
      contenido: json['contenido']?.toString() ??
          json['mensaje']?.toString() ??
          '',
      leida: valorLeida == true ||
          valorLeida == 1 ||
          valorLeida == '1' ||
          valorLeida.toString().toLowerCase() == 'true',
      fecha: json['created_at']?.toString() ?? '',
    );
  }

  NotificacionModel copyWith({
    bool? leida,
  }) {
    return NotificacionModel(
      id: id,
      circuloId: circuloId,
      tipo: tipo,
      titulo: titulo,
      contenido: contenido,
      leida: leida ?? this.leida,
      fecha: fecha,
    );
  }
}