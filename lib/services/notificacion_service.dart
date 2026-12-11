import '../core/network/api_client.dart';
import '../models/notificacion_model.dart';

class NotificacionService {
  final ApiClient _apiClient;

  const NotificacionService() : _apiClient = const ApiClient();

  Future<List<NotificacionModel>> getNotificaciones({
    bool? leida,
  }) async {
    String endpoint = '/notificaciones';

    if (leida != null) {
      endpoint += '?leida=$leida';
    }

    final response = await _apiClient.get(endpoint);

    final List<dynamic> data = response['data'] ?? [];

    return data
        .map(
          (json) => NotificacionModel.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  Future<NotificacionModel> marcarComoLeida(
    int notificacionId,
  ) async {
    final response = await _apiClient.put(
      '/notificaciones/$notificacionId/leer',
      {},
    );

    return NotificacionModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<void> marcarTodasComoLeidas() async {
    await _apiClient.put(
      '/notificaciones/leer-todas',
      {},
    );
  }
}