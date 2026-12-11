import 'package:flutter/material.dart';

import '../../../models/usuario_model.dart';
import '../../../services/usuario_service.dart';

class EditarPerfilPage extends StatefulWidget {
  final UsuarioModel usuario;

  const EditarPerfilPage({super.key, required this.usuario});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final UsuarioService _usuarioService = const UsuarioService();

  late final TextEditingController facultadController;
  late final TextEditingController carreraController;
  late final TextEditingController telefonoController;

  bool guardando = false;

  @override
  void initState() {
    super.initState();

    facultadController = TextEditingController(
      text: widget.usuario.facultad ?? '',
    );

    carreraController = TextEditingController(
      text: widget.usuario.carrera ?? '',
    );

    telefonoController = TextEditingController(
      text: widget.usuario.telefono ?? '',
    );
  }

  @override
  void dispose() {
    facultadController.dispose();
    carreraController.dispose();
    telefonoController.dispose();

    super.dispose();
  }

  Future<void> guardarCambios() async {
    if (guardando) return;

    FocusScope.of(context).unfocus();

    setState(() {
      guardando = true;
    });

    try {
      final usuarioActualizado = await _usuarioService.actualizarPerfil(
        usuarioId: widget.usuario.id,
        facultad: facultadController.text.trim(),
        carrera: carreraController.text.trim(),
        telefono: telefonoController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, usuarioActualizado);
    } catch (error) {
      if (!mounted) return;

      final mensaje = error.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        title: Text(
          'Editar perfil',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirEncabezado(context),

              const SizedBox(height: 26),

              Text(
                'Datos universitarios',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Actualiza la información que aparecerá en tu perfil.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 22),

              _campo(
                controller: facultadController,
                titulo: 'Facultad',
                textoAyuda: 'Ejemplo: Ingeniería Estadística e Informática',
                icono: Icons.school_rounded,
                accionTeclado: TextInputAction.next,
              ),

              const SizedBox(height: 18),

              _campo(
                controller: carreraController,
                titulo: 'Carrera profesional',
                textoAyuda: 'Ejemplo: Ingeniería de Sistemas',
                icono: Icons.menu_book_rounded,
                accionTeclado: TextInputAction.next,
              ),

              const SizedBox(height: 18),

              _campo(
                controller: telefonoController,
                titulo: 'Teléfono',
                textoAyuda: 'Ejemplo: 987654321',
                icono: Icons.phone_rounded,
                teclado: TextInputType.phone,
                accionTeclado: TextInputAction.done,
                onSubmitted: (_) => guardarCambios(),
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: colors.primary),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Tu nombre y correo no se modifican desde esta pantalla.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: guardando ? null : guardarCambios,
                  icon: guardando
                      ? SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            color: colors.onPrimary,
                            strokeWidth: 2.3,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    guardando ? 'Guardando...' : 'Guardar cambios',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    disabledBackgroundColor: colors.primary.withValues(
                      alpha: 0.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: guardando
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  icon: const Icon(Icons.close_rounded),
                  label: const Text(
                    'Cancelar',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    side: BorderSide(color: colors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirEncabezado(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C3DF4), Color(0xFFA83DE3), Color(0xFFE34394)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C3DF4).withValues(alpha: 0.23),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Icon(
              Icons.manage_accounts_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completa tu perfil',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Mantén tus datos académicos actualizados.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String titulo,
    required String textoAyuda,
    required IconData icono,
    TextInputType? teclado,
    TextInputAction? accionTeclado,
    ValueChanged<String>? onSubmitted,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextField(
      controller: controller,
      keyboardType: teclado,
      textInputAction: accionTeclado,
      onSubmitted: onSubmitted,
      style: theme.textTheme.bodyLarge,
      cursorColor: colors.primary,
      decoration: InputDecoration(
        labelText: titulo,
        hintText: textoAyuda,
        prefixIcon: Icon(icono, color: colors.primary),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.primary, width: 1.8),
        ),
      ),
    );
  }
}
