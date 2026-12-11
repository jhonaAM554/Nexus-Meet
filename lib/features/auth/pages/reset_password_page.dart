import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import 'login_page.dart';

class ResetPasswordPage extends StatefulWidget {
  final String correo;

  const ResetPasswordPage({
    super.key,
    required this.correo,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _codigoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmarController = TextEditingController();

  final AuthService _authService = AuthService();

  Timer? _timerExpiracion;
  Timer? _timerReenvio;

  bool _cargando = false;
  bool _reenviando = false;
  bool _ocultarPassword = true;
  bool _ocultarConfirmacion = true;

  int _segundosExpiracion = 15 * 60;
  int _segundosReenvio = 60;

  @override
  void initState() {
    super.initState();

    _iniciarTemporizadorExpiracion();
    _iniciarTemporizadorReenvio();

    _passwordController.addListener(_actualizarFortaleza);
  }

  @override
  void dispose() {
    _timerExpiracion?.cancel();
    _timerReenvio?.cancel();

    _codigoController.dispose();
    _passwordController.dispose();
    _confirmarController.dispose();

    super.dispose();
  }

  void _actualizarFortaleza() {
    if (mounted) {
      setState(() {});
    }
  }

  void _iniciarTemporizadorExpiracion() {
    _timerExpiracion?.cancel();

    setState(() {
      _segundosExpiracion = 15 * 60;
    });

    _timerExpiracion = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_segundosExpiracion <= 1) {
          timer.cancel();

          if (mounted) {
            setState(() {
              _segundosExpiracion = 0;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _segundosExpiracion--;
            });
          }
        }
      },
    );
  }

  void _iniciarTemporizadorReenvio() {
    _timerReenvio?.cancel();

    setState(() {
      _segundosReenvio = 60;
    });

    _timerReenvio = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_segundosReenvio <= 1) {
          timer.cancel();

          if (mounted) {
            setState(() {
              _segundosReenvio = 0;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _segundosReenvio--;
            });
          }
        }
      },
    );
  }

  String _formatearTiempo(int segundos) {
    final minutos = segundos ~/ 60;
    final restantes = segundos % 60;

    return '${minutos.toString().padLeft(2, '0')}:'
        '${restantes.toString().padLeft(2, '0')}';
  }

  int _nivelFortaleza(String password) {
    if (password.isEmpty) {
      return 0;
    }

    int puntos = 0;

    if (password.length >= 8) puntos++;
    if (RegExp(r'[A-Z]').hasMatch(password)) puntos++;
    if (RegExp(r'[a-z]').hasMatch(password)) puntos++;
    if (RegExp(r'[0-9]').hasMatch(password)) puntos++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) puntos++;

    if (puntos <= 2) return 1;
    if (puntos <= 4) return 2;

    return 3;
  }

  String _textoFortaleza(int nivel) {
    switch (nivel) {
      case 1:
        return 'Contraseña débil';
      case 2:
        return 'Contraseña media';
      case 3:
        return 'Contraseña fuerte';
      default:
        return '';
    }
  }

  Color _colorFortaleza(int nivel) {
    switch (nivel) {
      case 1:
        return Colors.redAccent;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.green;
      default:
        return Colors.transparent;
    }
  }

  Future<void> _reenviarCodigo() async {
    if (_segundosReenvio > 0 || _reenviando) {
      return;
    }

    setState(() {
      _reenviando = true;
    });

    try {
      final mensaje = await _authService.recuperarPassword(
        correo: widget.correo,
      );

      if (!mounted) return;

      _iniciarTemporizadorExpiracion();
      _iniciarTemporizadorReenvio();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final mensaje = e
          .toString()
          .replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _reenviando = false;
        });
      }
    }
  }

  Future<void> _restablecer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_segundosExpiracion == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'El código ha expirado. Solicita uno nuevo.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final mensaje = await _authService.restablecerPassword(
        correo: widget.correo,
        codigo: _codigoController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      final mensaje = e
          .toString()
          .replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final fortaleza = _nivelFortaleza(
      _passwordController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva contraseña'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(
                    Icons.lock_reset,
                    size: 80,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Restablece tu contraseña',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Escribe el código enviado a:\n${widget.correo}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _segundosExpiracion > 0
                        ? 'El código expira en '
                            '${_formatearTiempo(_segundosExpiracion)}'
                        : 'El código ha expirado',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _segundosExpiracion > 0
                          ? colors.primary
                          : Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _codigoController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 6,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Código de recuperación',
                      prefixIcon: Icon(Icons.pin_outlined),
                      counterText: '',
                    ),
                    validator: (value) {
                      final codigo = value?.trim() ?? '';

                      if (codigo.isEmpty) {
                        return 'Ingresa el código recibido';
                      }

                      if (codigo.length != 6) {
                        return 'El código debe tener 6 dígitos';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _ocultarPassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Nueva contraseña',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _ocultarPassword =
                                !_ocultarPassword;
                          });
                        },
                        icon: Icon(
                          _ocultarPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingresa la nueva contraseña';
                      }

                      if (value.length < 8) {
                        return 'Debe tener mínimo 8 caracteres';
                      }

                      return null;
                    },
                  ),
                  if (_passwordController.text.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: fortaleza / 3,
                      minHeight: 7,
                      color: _colorFortaleza(fortaleza),
                      backgroundColor:
                          colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _textoFortaleza(fortaleza),
                        style: TextStyle(
                          color: _colorFortaleza(fortaleza),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmarController,
                    obscureText: _ocultarConfirmacion,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _restablecer(),
                    decoration: InputDecoration(
                      labelText: 'Confirmar contraseña',
                      prefixIcon: const Icon(
                        Icons.lock_reset_outlined,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _ocultarConfirmacion =
                                !_ocultarConfirmacion;
                          });
                        },
                        icon: Icon(
                          _ocultarConfirmacion
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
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
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: _segundosReenvio == 0 &&
                            !_reenviando
                        ? _reenviarCodigo
                        : null,
                    child: _reenviando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            _segundosReenvio > 0
                                ? 'Reenviar código en '
                                    '${_segundosReenvio}s'
                                : 'Reenviar código',
                          ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed:
                          _cargando ? null : _restablecer,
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
                              'CAMBIAR CONTRASEÑA',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}