import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/gasto_model.dart';

class GastoService {
  final FlutterSecureStorage _storage;

  const GastoService()
      : _storage = const FlutterSecureStorage();

  Future<String> _obtenerToken() async {
    final token = await _storage.read(
      key: 'jwt_token',
    );

    if (token == null || token.isEmpty) {
      throw Exception('No existe una sesión activa');
    }

    return token;
  }

  Map<String, String> _headers(String token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<GastoModel>> getGastos(
    int circuloId,
  ) async {
    final token = await _obtenerToken();

    final response = await http.get(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/circulos/$circuloId/gastos',
      ),
      headers: _headers(token),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 200) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }

    final data = json['data'];

    if (data is! List) {
      return [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(GastoModel.fromJson)
        .toList();
  }

  Future<GastoModel> getGasto(
    int gastoId,
  ) async {
    final token = await _obtenerToken();

    final response = await http.get(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/gastos/$gastoId',
      ),
      headers: _headers(token),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 200) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }

    final data = json['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'El servidor devolvió un gasto inválido',
      );
    }

    return GastoModel.fromJson(data);
  }

  Future<GastoModel> crearGasto({
    required int circuloId,
    required double montoTotal,
    required List<int> miembrosIds,
    String? descripcion,
    int? eventoId,
  }) async {
    final token = await _obtenerToken();

    final body = <String, dynamic>{
      'monto_total': montoTotal,
      'miembros_ids': miembrosIds,
    };

    if (descripcion != null &&
        descripcion.trim().isNotEmpty) {
      body['descripcion'] = descripcion.trim();
    }

    if (eventoId != null) {
      body['evento_id'] = eventoId;
    }

    final response = await http.post(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/circulos/$circuloId/gastos',
      ),
      headers: _headers(token),
      body: jsonEncode(body),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 201) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }

    final data = json['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'El servidor devolvió un gasto inválido',
      );
    }

    return GastoModel.fromJson(data);
  }

  Future<GastoModel> actualizarGasto({
    required int gastoId,
    double? montoTotal,
    String? descripcion,
  }) async {
    final token = await _obtenerToken();

    final body = <String, dynamic>{};

    if (montoTotal != null) {
      body['monto_total'] = montoTotal;
    }

    if (descripcion != null) {
      body['descripcion'] = descripcion.trim();
    }

    final response = await http.put(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/gastos/$gastoId',
      ),
      headers: _headers(token),
      body: jsonEncode(body),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 200) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }

    final data = json['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'El servidor devolvió un gasto inválido',
      );
    }

    return GastoModel.fromJson(data);
  }

  Future<void> eliminarGasto(
    int gastoId,
  ) async {
    final token = await _obtenerToken();

    final response = await http.delete(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/gastos/$gastoId',
      ),
      headers: _headers(token),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 200) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }
  }

  Future<void> marcarPagado({
    required int gastoId,
    required int usuarioId,
  }) async {
    final token = await _obtenerToken();

    final response = await http.put(
      Uri.parse(
        '${ApiConstants.baseUrl}'
        '/gastos/$gastoId'
        '/detalle/$usuarioId/pagar',
      ),
      headers: _headers(token),
    );

    final json = _decodificarRespuesta(response);

    if (response.statusCode != 200) {
      throw Exception(
        _obtenerMensajeError(json),
      );
    }
  }

  Map<String, dynamic> _decodificarRespuesta(
    http.Response response,
  ) {
    if (response.body.trim().isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      return {
        'message':
            'Respuesta inválida del servidor',
      };
    }
  }

  String _obtenerMensajeError(
    Map<String, dynamic> json,
  ) {
    final mensaje = json['message'];

    if (mensaje != null &&
        mensaje.toString().isNotEmpty) {
      return mensaje.toString();
    }

    final errors = json['errors'];

    if (errors is Map<String, dynamic>) {
      for (final valor in errors.values) {
        if (valor is List && valor.isNotEmpty) {
          return valor.first.toString();
        }

        if (valor != null) {
          return valor.toString();
        }
      }
    }

    return 'Ocurrió un error con el gasto';
  }
}