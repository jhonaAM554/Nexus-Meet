import '../core/network/api_client.dart';
import '../models/evento_model.dart';

class EventoService {
  final ApiClient _apiClient;

  const EventoService()
      : _apiClient = const ApiClient();

  Future<List<EventoModel>> getEventos(
    int circuloId,
  ) async {
    final response = await _apiClient.get(
      '/circulos/$circuloId/eventos',
    );

    final data = response['data'];

    if (data is! List) {
      return [];
    }

    return data
        .map(
          (json) => EventoModel.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  Future<EventoModel> crearEvento({
    required int circuloId,
    required String tipo,
    required String titulo,
    required DateTime fechaHora,
    String? descripcion,
    String? ubicacion,
    int? responsableId,
  }) async {
    final data = <String, dynamic>{
      'tipo': tipo,
      'titulo': titulo.trim(),
      'fecha_hora': fechaHora.toIso8601String(),
    };

    if (descripcion != null &&
        descripcion.trim().isNotEmpty) {
      data['descripcion'] = descripcion.trim();
    }

    if (ubicacion != null &&
        ubicacion.trim().isNotEmpty) {
      data['ubicacion'] = ubicacion.trim();
    }

    if (responsableId != null) {
      data['responsable_id'] = responsableId;
    }

    final response = await _apiClient.post(
      '/circulos/$circuloId/eventos',
      data,
    );

    return EventoModel.fromJson(
      Map<String, dynamic>.from(
        response['data'],
      ),
    );
  }

  Future<void> cancelarEvento(
    int eventoId,
  ) async {
    await _apiClient.delete(
      '/eventos/$eventoId',
    );
  }
}