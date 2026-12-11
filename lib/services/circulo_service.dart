import '../core/network/api_client.dart';
import '../models/circulo_model.dart';

class CirculoService {
  final ApiClient _apiClient;

  const CirculoService() : _apiClient = const ApiClient();

  Future<List<CirculoModel>> getCirculos() async {
    final response = await _apiClient.get('/circulos');

    final List<dynamic> data = response['data'];

    return data
        .map((json) => CirculoModel.fromJson(json))
        .toList();
  }

  Future<List<CirculoModel>> buscarCirculos({
    String? texto,
    String? curso,
    String? tipo,
  }) async {
    String endpoint = '/circulos';

    final List<String> parametros = [];

    if (texto != null && texto.isNotEmpty) {
      parametros.add('q=$texto');
    }

    if (curso != null && curso.isNotEmpty) {
      parametros.add('curso=$curso');
    }

    if (tipo != null && tipo.isNotEmpty) {
      parametros.add('tipo=$tipo');
    }

    if (parametros.isNotEmpty) {
      endpoint += '?${parametros.join('&')}';
    }

    final response = await _apiClient.get(endpoint);

    final List<dynamic> data = response['data'];

    return data
        .map((json) => CirculoModel.fromJson(json))
        .toList();
  }

  Future<CirculoModel> crearCirculo({
    required String nombre,
    required String descripcion,
    required String curso,
    required String tipo,
    required int maxMiembros,
  }) async {
    final response = await _apiClient.post(
      '/circulos',
      {
        'nombre': nombre,
        'descripcion': descripcion,
        'curso': curso,
        'tipo': tipo,
        'max_miembros': maxMiembros,
      },
    );

    return CirculoModel.fromJson(response['data']);
  }

  Future<void> unirseCirculo(String codigo) async {
    await _apiClient.post(
      '/circulos/join',
      {
        'codigo_invitacion': codigo,
      },
    );
  }

  Future<CirculoModel> obtenerCirculo(int id) async {
    final response = await _apiClient.get(
      '/circulos/$id',
    );

    return CirculoModel.fromJson(response['data']);
  }

  Future<void> salirCirculo(int id) async {
    await _apiClient.post(
      '/circulos/$id/leave',
      {},
    );
  }
}