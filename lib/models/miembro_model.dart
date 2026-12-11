class MiembroModel {
  final int id;
  final String nombre;
  final String rol;
  final String estado;

  MiembroModel({
    required this.id,
    required this.nombre,
    required this.rol,
    required this.estado,
  });

  factory MiembroModel.fromJson(Map<String, dynamic> json) {
    return MiembroModel(
      id: int.tryParse(json['id'].toString()) ?? 0,

      nombre: json['nombre']?.toString() ?? json['name']?.toString() ?? '',

      rol: json['pivot']?['rol']?.toString() ?? '',

      estado: json['pivot']?['estado']?.toString() ?? '',
    );
  }
}
