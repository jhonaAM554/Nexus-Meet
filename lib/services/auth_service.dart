import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/network/api_client.dart';
import '../models/usuario_model.dart';

class AuthService {
  final ApiClient _api = const ApiClient();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void>? _googleInicializado;

  static const String _serverClientId =
      '812335086237-cke9b4fpdhv76l6eoqh2fk444gdie9mn.apps.googleusercontent.com';

  Future<void> _inicializarGoogle() {
    return _googleInicializado ??= _googleSignIn.initialize(
      serverClientId: _serverClientId,
    );
  }

  Future<UsuarioModel> login({
    required String correo,
    required String password,
  }) async {
    final body = await _api.post('/auth/login', {
      'correo': correo.trim(),
      'password': password,
    });

    final token = body['token']?.toString();
    final usuario = body['data'];

    if (token == null || usuario == null) {
      throw Exception('Respuesta inválida del servidor');
    }

    await guardarToken(token);

    return UsuarioModel.fromJson(usuario);
  }

  Future<UsuarioModel> register({
    required String nombre,
    required String apellido,
    required String correo,
    required String password,
  }) async {
    final body = await _api.post('/auth/register', {
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'correo': correo.trim(),
      'password': password,
    });

    final token = body['token']?.toString();
    final usuario = body['data'];

    if (token == null || usuario == null) {
      throw Exception('Respuesta inválida del servidor');
    }

    await guardarToken(token);

    return UsuarioModel.fromJson(usuario);
  }

  Future<UsuarioModel> loginGoogle() async {
    try {
      await _inicializarGoogle();

      final GoogleSignInAccount cuentaGoogle = await _googleSignIn
          .authenticate();

      final GoogleSignInAuthentication autenticacionGoogle =
          cuentaGoogle.authentication;

      final String? googleIdToken = autenticacionGoogle.idToken;

      if (googleIdToken == null || googleIdToken.isEmpty) {
        throw Exception('Google no devolvió un token de autenticación');
      }

      final OAuthCredential credencial = GoogleAuthProvider.credential(
        idToken: googleIdToken,
      );

      final UserCredential resultadoFirebase = await _firebaseAuth
          .signInWithCredential(credencial);

      final User? usuarioFirebase = resultadoFirebase.user;

      if (usuarioFirebase == null) {
        throw Exception('Firebase no devolvió el usuario autenticado');
      }

      final String? firebaseIdToken = await usuarioFirebase.getIdToken(true);

      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception('No se pudo obtener el token de Firebase');
      }

      final body = await _api.post('/auth/google', {
        'id_token': firebaseIdToken,
      });

      final String? token = body['token']?.toString();

      final dynamic usuario = body['data'];

      if (token == null || token.isEmpty || usuario == null) {
        throw Exception('Respuesta inválida del servidor');
      }

      await guardarToken(token);

      return UsuarioModel.fromJson(usuario);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw Exception('Inicio de sesión cancelado');
      }

      throw Exception(e.description ?? 'No se pudo iniciar sesión con Google');
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'account-exists-with-different-credential':
          throw Exception(
            'Ya existe una cuenta con este correo usando otro método',
          );

        case 'invalid-credential':
          throw Exception('La credencial de Google no es válida');

        case 'network-request-failed':
          throw Exception('No hay conexión a Internet');

        case 'user-disabled':
          throw Exception('Esta cuenta está desactivada');

        case 'operation-not-allowed':
          throw Exception(
            'El inicio de sesión con Google no está habilitado en Firebase',
          );

        default:
          throw Exception(e.message ?? 'Error de autenticación con Firebase');
      }
    } catch (e) {
      final mensaje = e.toString().replaceFirst('Exception: ', '');

      throw Exception(mensaje);
    }
  }

  Future<void> guardarToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  Future<String?> obtenerToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  Future<UsuarioModel> obtenerUsuarioActual() async {
    try {
      final body = await _api.get('/auth/me');

      return UsuarioModel.fromJson(body['data']);
    } catch (_) {
      await _storage.delete(key: 'jwt_token');

      throw Exception('Sesión expirada');
    }
  }

  Future<String> recuperarPassword({required String correo}) async {
    final body = await _api.post('/auth/forgot-password', {
      'correo': correo.trim(),
    });

    return body['message']?.toString() ??
        'Se enviaron las instrucciones de recuperación.';
  }

  Future<String> restablecerPassword({
    required String correo,
    required String codigo,
    required String password,
  }) async {
    final body = await _api.post('/auth/reset-password', {
      'correo': correo.trim(),
      'codigo': codigo.trim(),
      'password': password,
      'password_confirmation': password,
    });

    return body['message']?.toString() ??
        'La contraseña fue actualizada correctamente.';
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', {});
    } catch (_) {}

    await _storage.delete(key: 'jwt_token');

    await _firebaseAuth.signOut();

    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }
}
