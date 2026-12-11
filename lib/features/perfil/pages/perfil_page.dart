import 'package:flutter/material.dart';

import '../../../models/usuario_model.dart';
import 'editar_perfil_page.dart';

class PerfilPage extends StatefulWidget {
  final UsuarioModel usuario;

  const PerfilPage({
    super.key,
    required this.usuario,
  });

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  late UsuarioModel usuarioActual;

  @override
  void initState() {
    super.initState();
    usuarioActual = widget.usuario;
  }

  String get _nombreCompleto {
    final apellido = usuarioActual.apellido?.trim() ?? '';

    return apellido.isEmpty
        ? usuarioActual.nombre
        : '${usuarioActual.nombre} $apellido';
  }

  String get _iniciales {
    final nombre = usuarioActual.nombre.trim();
    final apellido = usuarioActual.apellido?.trim() ?? '';

    final primeraInicial =
        nombre.isNotEmpty ? nombre[0].toUpperCase() : '';

    final segundaInicial =
        apellido.isNotEmpty ? apellido[0].toUpperCase() : '';

    final iniciales = '$primeraInicial$segundaInicial';

    return iniciales.isEmpty ? '?' : iniciales;
  }

  Future<void> _editarPerfil() async {
    final actualizado = await Navigator.push<UsuarioModel>(
      context,
      MaterialPageRoute(
        builder: (_) => EditarPerfilPage(
          usuario: usuarioActual,
        ),
      ),
    );

    if (!mounted || actualizado == null) return;

    setState(() {
      usuarioActual = actualizado;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil actualizado correctamente'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            35,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirEncabezado(context),

              const SizedBox(height: 26),

              Text(
                'Información personal',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              _datoPerfil(
                icono: Icons.school_rounded,
                titulo: 'Facultad',
                valor: usuarioActual.facultad,
              ),

              _datoPerfil(
                icono: Icons.menu_book_rounded,
                titulo: 'Carrera profesional',
                valor: usuarioActual.carrera,
              ),

              _datoPerfil(
                icono: Icons.phone_rounded,
                titulo: 'Teléfono',
                valor: usuarioActual.telefono,
              ),

              _datoPerfil(
                icono: Icons.email_rounded,
                titulo: 'Correo electrónico',
                valor: usuarioActual.email,
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton.icon(
                  onPressed: _editarPerfil,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text(
                    'Editar perfil',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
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

    final tieneFoto =
        usuarioActual.foto != null &&
        usuarioActual.foto!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        22,
        26,
        22,
        24,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6C3DF4),
            Color(0xFFA93DE2),
            Color(0xFFE34394),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C3DF4)
                .withValues(alpha: 0.25),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 120,
                height: 120,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.8),
                    width: 3,
                  ),
                ),
                child: CircleAvatar(
                  backgroundColor:
                      Colors.white.withValues(alpha: 0.18),
                  backgroundImage: tieneFoto
                      ? NetworkImage(usuarioActual.foto!)
                      : null,
                  child: !tieneFoto
                      ? Text(
                          _iniciales,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),

              Positioned(
                right: -3,
                bottom: 5,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 4,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _editarPerfil,
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Icon(
                        Icons.edit_rounded,
                        color: Color(0xFF6C3DF4),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            _nombreCompleto,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            usuarioActual.email,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Text(
                  'Perfil universitario',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _datoPerfil({
    required IconData icono,
    required String titulo,
    required String? valor,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final texto =
        valor == null || valor.trim().isEmpty
        ? 'No registrado'
        : valor.trim();

    final registrado = texto != 'No registrado';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icono,
              color: colors.onPrimaryContainer,
              size: 25,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  texto,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: registrado
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            registrado
                ? Icons.check_circle_rounded
                : Icons.info_outline_rounded,
            color: registrado
                ? Colors.green
                : colors.onSurfaceVariant,
            size: 21,
          ),
        ],
      ),
    );
  }
}