import '../core/network/api_client.dart';
import '../models/usuario_model.dart';

class UsuarioService {
  final ApiClient _apiClient;

  const UsuarioService() : _apiClient = const ApiClient();


  Future<UsuarioModel> getUsuarioActual() async {
    final response = await _apiClient.get('/auth/me');

    return UsuarioModel.fromJson(response['data']);
  }


  Future<UsuarioModel> actualizarPerfil({
    required int usuarioId,
    String? facultad,
    String? carrera,
    String? telefono,
  }) async {

    final response = await _apiClient.put(
      '/usuarios/$usuarioId',
      {
        'facultad': facultad,
        'carrera': carrera,
        'telefono': telefono,
      },
    );


    return UsuarioModel.fromJson(
      response['data'],
    );
  }
}