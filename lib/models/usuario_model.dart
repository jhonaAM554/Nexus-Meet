class UsuarioModel {
  final int id;

  final String nombre;
  final String email;

  final String? foto;

  final String? apellido;
  final String? googleId;
  final String? facultad;
  final String? carrera;
  final String? telefono;

  final DateTime? emailVerificadoEn;

  final bool activo;
  final bool esAdminPlataforma;


  UsuarioModel({
    required this.id,

    required this.nombre,

    required this.email,

    this.foto,

    this.apellido,
    this.googleId,
    this.facultad,
    this.carrera,
    this.telefono,

    this.emailVerificadoEn,

    this.activo = true,
    this.esAdminPlataforma = false,
  });


  factory UsuarioModel.fromJson(Map<String, dynamic> json) {

    return UsuarioModel(

      id: int.tryParse(
        json['id'].toString(),
      ) ?? 0,


      nombre: json['nombre']?.toString()
          ??
          json['name']?.toString()
          ??
          '',


      email: json['email']?.toString()
          ??
          json['correo']?.toString()
          ??
          '',


      foto: json['foto']?.toString()
          ??
          json['foto_perfil_url']?.toString(),


      apellido:
          json['apellido']?.toString(),


      googleId:
          json['google_id']?.toString(),


      facultad:
          json['facultad']?.toString(),


      carrera:
          json['carrera']?.toString(),


      telefono:
          json['telefono']?.toString(),


      emailVerificadoEn:
          json['email_verificado_en'] != null
              ? DateTime.tryParse(
                  json['email_verificado_en'].toString(),
                )
              : null,


      activo:
          json['activo'] == true ||
          json['activo'] == 1,


      esAdminPlataforma:
          json['es_admin_plataforma'] == true ||
          json['es_admin_plataforma'] == 1,

    );
  }
}