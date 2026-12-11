class MensajeModel {
  final int id;

  final String mensaje;

  final int usuarioId;

  final String usuario;

  final String? foto;

  final DateTime? fecha;

  final String tipo;

  final String? archivoUrl;

  final String? nombreArchivo;

  MensajeModel({
    required this.id,
    required this.mensaje,
    required this.usuarioId,
    required this.usuario,
    required this.foto,
    required this.fecha,
    required this.tipo,
    required this.archivoUrl,
    required this.nombreArchivo,
  });

  factory MensajeModel.fromJson(Map<String, dynamic> json) {
    final usuarioData = json['usuario'];

    final contenido =
        json['contenido']?.toString() ?? json['mensaje']?.toString() ?? '';

    final tipo = json['tipo']?.toString() ?? 'texto';

    String? archivoUrl;

    String? nombreArchivo;

    /*
     * El backend guarda:
     *
     * URL|NOMBRE
     */
    if ((tipo == 'imagen' || tipo == 'archivo') && contenido.contains('|')) {
      final partes = contenido.split('|');

      archivoUrl = partes[0];

      if (partes.length > 1) {
        nombreArchivo = partes.sublist(1).join('|');
      }
    }

    return MensajeModel(
      id: int.tryParse(json['id'].toString()) ?? 0,

      mensaje: contenido,

      usuarioId:
          int.tryParse(
            (json['usuario_id'] ?? usuarioData?['id'] ?? 0).toString(),
          ) ??
          0,

      usuario: usuarioData?['nombre']?.toString() ?? 'Usuario',

      foto: usuarioData?['foto_perfil_url']?.toString(),

      fecha: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,

      tipo: tipo,

      archivoUrl: archivoUrl,

      nombreArchivo: nombreArchivo,
    );
  }

  bool get esImagen {
    return tipo == 'imagen';
  }

  bool get esArchivo {
    return tipo == 'archivo';
  }

  bool get esTexto {
    return tipo == 'texto';
  }
}
