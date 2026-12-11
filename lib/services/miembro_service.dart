import '../core/network/api_client.dart';

import '../models/miembro_model.dart';

class MiembroService {
  final ApiClient _apiClient;

  const MiembroService() : _apiClient = const ApiClient();

  Future<List<MiembroModel>> getMiembros(int circuloId) async {
    final response = await _apiClient.get('/circulos/$circuloId/miembros');

    final List<dynamic> data = response['data'];

    return data.map((json) => MiembroModel.fromJson(json)).toList();
  }
}
