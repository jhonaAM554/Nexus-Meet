class CirculoModel {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? curso;
  final String? tipo;
  final String? codigoInvitacion;
  final int miembros;
  final int? maxMiembros;

  CirculoModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.curso,
    this.tipo,
    this.codigoInvitacion,
    required this.miembros,
    this.maxMiembros,
  });

  factory CirculoModel.fromJson(Map<String, dynamic> json) {
    return CirculoModel(
      id: int.tryParse(json['id'].toString()) ?? 0,

      nombre: json['nombre'] ?? '',

      descripcion: json['descripcion'],

      curso: json['curso'],

      tipo: json['tipo'],

      codigoInvitacion: json['codigo_invitacion'],

      miembros:
          int.tryParse((json['miembros_count'] ?? 0).toString()) ?? 0,

      maxMiembros:
          int.tryParse((json['max_miembros'] ?? '').toString()),
    );
  }
}