import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';
import '../../../models/usuario_model.dart';
import '../../../core/widgets/main_page.dart';
import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _verificarSesion();
  }

  Future<void> _verificarSesion() async {
    await Future.delayed(
      const Duration(milliseconds: 900),
    );

    final token = await _authService.obtenerToken();

    if (!mounted) return;

    if (token == null || token.isEmpty) {
      _irAlLogin();
      return;
    }

    try {
      final UsuarioModel usuario =
          await _authService.obtenerUsuarioActual();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainPage(
            usuario: usuario,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      _irAlLogin();
    }
  }

  void _irAlLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 220,
            ),
            const SizedBox(height: 40),
            CircularProgressIndicator(
              color: colors.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Cargando...',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}