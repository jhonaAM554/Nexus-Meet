import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/mensaje_model.dart';

class MensajeService {
  final ApiClient _apiClient;

  const MensajeService() : _apiClient = const ApiClient();

  Future<List<MensajeModel>> getMensajes(int circuloId) async {
    final response = await _apiClient.get('/circulos/$circuloId/mensajes');

    final List<dynamic> data = response;

    return data.map((json) => MensajeModel.fromJson(json)).toList();
  }

  Future<void> enviarMensaje(int circuloId, String mensaje) async {
    await _apiClient.post('/circulos/$circuloId/mensajes', {
      'contenido': mensaje,
      'tipo': 'texto',
    });
  }

  Future<MensajeModel> enviarArchivo({
    required int circuloId,
    required File archivo,
    required String tipo,
  }) async {
    const storage = FlutterSecureStorage();

    final token = await storage.read(key: 'jwt_token');

    if (token == null || token.isEmpty) {
      throw Exception('No existe el token de sesión');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConstants.baseUrl}/circulos/$circuloId/mensajes'),
    );

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields.addAll({'tipo': tipo, 'contenido': ''});

    request.files.add(
      await http.MultipartFile.fromPath(
        'archivo',
        archivo.path,
        contentType: MediaType('application', 'octet-stream'),
      ),
    );

    final response = await request.send();

    final body = await response.stream.bytesToString();

    if (response.statusCode == 201) {
      final json = jsonDecode(body);

      return MensajeModel.fromJson(json['data']);
    }

    throw Exception('Error enviando archivo: $body');
  }

  Future<void> eliminarMensaje(int mensajeId) async {
    await _apiClient.delete('/mensajes/$mensajeId');
  }
}
