import 'dart:io';

import '../services/material_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ArchivoService {

  final MaterialService materialService = const MaterialService();

  final FlutterSecureStorage storage =
      const FlutterSecureStorage();


  Future<void> subirArchivo({
    required int circuloId,
    required File archivo,
  }) async {

    final token =
        await storage.read(key: 'jwt_token');


    if(token == null){
      throw Exception("Token no encontrado");
    }


    await materialService.subirMaterial(
      circuloId: circuloId,
      archivo: archivo,
      token: token,
    );

  }

}