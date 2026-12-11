import '../core/network/api_client.dart';

import '../models/circulo_model.dart';
import '../models/evento_model.dart';

class CirculoDetailService {
  final ApiClient _apiClient;

  const CirculoDetailService() : _apiClient = const ApiClient();

  Future<CirculoModel> getCirculo(int id) async {
    final response = await _apiClient.get('/circulos/$id');

    return CirculoModel.fromJson(response['data']);
  }

  Future<List<EventoModel>> getEventos(int id) async {
    final response = await _apiClient.get('/circulos/$id/eventos');

    final List<dynamic> data = response['data'];

    return data.map((json) => EventoModel.fromJson(json)).toList();
  }

  Future<void> salirCirculo(int id) async {
    await _apiClient.post('/circulos/$id/leave', {});
  }
}
