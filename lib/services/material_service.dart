import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/material_model.dart';

class MaterialService {
  final ApiClient _apiClient;

  const MaterialService() : _apiClient = const ApiClient();

  // Obtener materiales del círculo
  Future<List<MaterialModel>> getMateriales(int circuloId) async {
    final response = await _apiClient.get('/circulos/$circuloId/materiales');

    final List<dynamic> data = response['data'];

    return data.map((json) => MaterialModel.fromJson(json)).toList();
  }

  // Subir material
  Future<MaterialModel> subirMaterial({
    required int circuloId,

    required File archivo,

    required String token,
  }) async {
    final request = http.MultipartRequest(
      'POST',

      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/circulos/$circuloId/materiales',
      ),
    );

    request.headers.addAll({
      'Accept': 'application/json',

      'Authorization': 'Bearer $token',
    });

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

      return MaterialModel.fromJson(json['data']);
    }

    throw Exception('Error subiendo material: $body');
  }

  // Eliminar material
  Future<void> eliminarMaterial(int materialId) async {
    const storage = FlutterSecureStorage();

    final token = await storage.read(key: 'jwt_token');

    if (token == null || token.isEmpty) {
      throw Exception('No existe el token de sesión');
    }

    final response = await http.delete(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/materiales/$materialId',
      ),

      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      String mensaje = 'No se pudo eliminar el material';

      try {
        final error = jsonDecode(response.body);

        mensaje = error['message'] ?? mensaje;
      } catch (_) {}

      throw Exception(mensaje);
    }
  }
}
