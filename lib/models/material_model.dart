class MaterialModel {
  final int id;

  final int circuloId;

  final int usuarioId;

  final String nombreArchivo;

  final String urlArchivo;

  final String tipoArchivo;

  final int tamanoBytes;

  MaterialModel({
    required this.id,

    required this.circuloId,

    required this.usuarioId,

    required this.nombreArchivo,

    required this.urlArchivo,

    required this.tipoArchivo,

    required this.tamanoBytes,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id'] ?? 0,

      circuloId: json['circulo_id'] ?? 0,

      usuarioId: json['usuario_id'] ?? 0,

      nombreArchivo: json['nombre_archivo'] ?? '',

      urlArchivo: json['url_archivo'] ?? '',

      tipoArchivo: json['tipo_archivo'] ?? '',

      tamanoBytes: json['tamano_bytes'] ?? 0,
    );
  }

  // Para saber si es imagen
  bool get esImagen {
    final extension = tipoArchivo.toLowerCase();

    return extension.contains('jpg') ||
        extension.contains('jpeg') ||
        extension.contains('png') ||
        extension.contains('webp');
  }

  // Para saber si es PDF
  bool get esPdf {
    return tipoArchivo.toLowerCase().contains('pdf');
  }

  // Para mostrar tamaño bonito
  String get tamanoFormateado {
    if (tamanoBytes < 1024) {
      return '$tamanoBytes B';
    }

    if (tamanoBytes < 1024 * 1024) {
      return '${(tamanoBytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(tamanoBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // Nombre de extensión
  String get extension {
    if (!tipoArchivo.contains('.')) {
      return tipoArchivo.toUpperCase();
    }

    return tipoArchivo.split('.').last.toUpperCase();
  }
}
