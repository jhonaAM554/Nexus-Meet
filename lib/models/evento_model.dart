class EventoModel {
  final int id;
  final String titulo;
  final String fecha;
  final String hora;
  final String tipo;

  const EventoModel({
    required this.id,
    required this.titulo,
    required this.fecha,
    required this.hora,
    required this.tipo,
  });

  factory EventoModel.fromJson(Map<String, dynamic> json) {
    final fechaHoraTexto =
        json['fecha_hora']?.toString() ?? '';

    String fecha = '';
    String hora = '';

    if (fechaHoraTexto.isNotEmpty) {
      final fechaHora = DateTime.tryParse(fechaHoraTexto);

      if (fechaHora != null) {
        fecha =
            '${fechaHora.year.toString().padLeft(4, '0')}-'
            '${fechaHora.month.toString().padLeft(2, '0')}-'
            '${fechaHora.day.toString().padLeft(2, '0')}';

        hora =
            '${fechaHora.hour.toString().padLeft(2, '0')}:'
            '${fechaHora.minute.toString().padLeft(2, '0')}';
      } else {
        final partes =
            fechaHoraTexto.replaceAll('T', ' ').split(' ');

        fecha = partes.isNotEmpty ? partes[0] : '';
        hora = partes.length > 1
            ? partes[1].substring(
                0,
                partes[1].length >= 5 ? 5 : partes[1].length,
              )
            : '';
      }
    }

    return EventoModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      titulo: json['titulo']?.toString() ?? 'Sin título',
      fecha: fecha,
      hora: hora,
      tipo: json['tipo']?.toString() ?? 'Evento',
    );
  }

  DateTime? get fechaHora {
    if (fecha.isEmpty) return null;

    return DateTime.tryParse(
      '${fecha}T${hora.isEmpty ? '00:00' : hora}',
    );
  }
}