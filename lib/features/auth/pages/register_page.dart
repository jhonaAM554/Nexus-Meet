import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';
import '../../../models/usuario_model.dart';
import '../../../core/widgets/main_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmarPasswordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _cargando = false;
  bool _ocultarPassword = true;
  bool _ocultarConfirmacion = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmarPasswordController.dispose();

    super.dispose();
  }

  Future<void> _registrarse() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final UsuarioModel usuario = await _authService.register(
        nombre: _nombreController.text.trim(),

        apellido: _apellidoController.text.trim(),

        correo: _correoController.text.trim(),

        password: _passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (_) => MainPage(usuario: usuario)),

        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      final mensaje = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  InputDecoration _decoracionCampo({
    required String label,

    required IconData icono,

    Widget? suffixIcon,
  }) {
    const morado = Color(0xFF7A45F8);

    const campo = Color(0xFF15151F);

    return InputDecoration(
      labelText: label,

      labelStyle: const TextStyle(color: Colors.white60),

      prefixIcon: Icon(icono, color: morado),

      suffixIcon: suffixIcon,

      filled: true,

      fillColor: campo,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: const BorderSide(color: Colors.white12),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: const BorderSide(color: morado, width: 2),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: const BorderSide(color: Colors.redAccent),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const fondo = Color(0xFF09090F);

    const morado = Color(0xFF7A45F8);

    return Scaffold(
      backgroundColor: fondo,

      appBar: AppBar(
        backgroundColor: fondo,

        foregroundColor: Colors.white,

        elevation: 0,

        centerTitle: false,

        titleSpacing: 0,

        title: const Text(
          'Crear cuenta',

          style: TextStyle(
            color: Colors.white,

            fontSize: 20,

            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                Image.asset('assets/images/logo.png', width: 170),

                const SizedBox(height: 8),

                const Text(
                  'Únete a NexusMeet',

                  style: TextStyle(
                    color: Colors.white,

                    fontSize: 28,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Completa tus datos para crear tu cuenta',

                  textAlign: TextAlign.center,

                  style: TextStyle(color: Colors.white60, fontSize: 15),
                ),

                const SizedBox(height: 30),
                TextFormField(
                  controller: _nombreController,

                  textCapitalization: TextCapitalization.words,

                  textInputAction: TextInputAction.next,

                  style: const TextStyle(color: Colors.white),

                  decoration: _decoracionCampo(
                    label: 'Nombre',

                    icono: Icons.person_outline,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu nombre';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _apellidoController,

                  textCapitalization: TextCapitalization.words,

                  textInputAction: TextInputAction.next,

                  style: const TextStyle(color: Colors.white),

                  decoration: _decoracionCampo(
                    label: 'Apellido',

                    icono: Icons.badge_outlined,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu apellido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _correoController,

                  keyboardType: TextInputType.emailAddress,

                  textInputAction: TextInputAction.next,

                  style: const TextStyle(color: Colors.white),

                  decoration: _decoracionCampo(
                    label: 'Correo electrónico',

                    icono: Icons.email_outlined,
                  ),

                  validator: (value) {
                    final correo = value?.trim() ?? '';

                    if (correo.isEmpty) {
                      return 'Ingresa tu correo';
                    }

                    final valido = RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(correo);

                    if (!valido) {
                      return 'Ingresa un correo válido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,

                  obscureText: _ocultarPassword,

                  textInputAction: TextInputAction.next,

                  style: const TextStyle(color: Colors.white),

                  decoration: _decoracionCampo(
                    label: 'Contraseña',

                    icono: Icons.lock_outline,

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _ocultarPassword = !_ocultarPassword;
                        });
                      },

                      icon: Icon(
                        _ocultarPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,

                        color: Colors.white54,
                      ),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa una contraseña';
                    }

                    if (value.length < 8) {
                      return 'Debe tener mínimo 8 caracteres';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmarPasswordController,

                  obscureText: _ocultarConfirmacion,

                  textInputAction: TextInputAction.done,

                  onFieldSubmitted: (_) => _registrarse(),

                  style: const TextStyle(color: Colors.white),

                  decoration: _decoracionCampo(
                    label: 'Confirmar contraseña',

                    icono: Icons.lock_reset_outlined,

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _ocultarConfirmacion = !_ocultarConfirmacion;
                        });
                      },

                      icon: Icon(
                        _ocultarConfirmacion
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,

                        color: Colors.white54,
                      ),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirma tu contraseña';
                    }

                    if (value != _passwordController.text) {
                      return 'Las contraseñas no coinciden';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 26),

                SizedBox(
                  width: double.infinity,

                  height: 54,

                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6C3DF4),

                          Color(0xFFD93C98),

                          Color(0xFFFF7A3D),
                        ],
                      ),

                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: FilledButton(
                      onPressed: _cargando ? null : _registrarse,

                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,

                        disabledBackgroundColor: Colors.transparent,

                        shadowColor: Colors.transparent,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),

                      child: _cargando
                          ? const SizedBox(
                              width: 22,

                              height: 22,

                              child: CircularProgressIndicator(
                                strokeWidth: 2,

                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'CREAR CUENTA',

                              style: TextStyle(
                                color: Colors.white,

                                fontWeight: FontWeight.bold,

                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Text(
                      '¿Ya tienes una cuenta?',

                      style: TextStyle(color: Colors.white70),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      child: const Text(
                        'Inicia sesión',

                        style: TextStyle(
                          color: morado,

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
