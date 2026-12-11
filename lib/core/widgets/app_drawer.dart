import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/usuario_model.dart';

import '../../services/auth_service.dart';
import '../../features/auth/pages/login_page.dart';

import '../language/language_provider.dart';

class AppDrawer extends StatelessWidget {
  final UsuarioModel usuario;

  final int paginaActual;

  final Function(int) onCambiarPagina;

  const AppDrawer({
    super.key,

    required this.usuario,

    required this.paginaActual,

    required this.onCambiarPagina,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final language = context.watch<LanguageProvider>();

    return Drawer(
      backgroundColor: colors.surface,

      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // CABECERA
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF6C3DF4),

                      Color(0xFFD93C98),

                      Color(0xFFFF7A3D),
                    ],

                    begin: Alignment.topLeft,

                    end: Alignment.bottomRight,
                  ),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    CircleAvatar(
                      radius: 30,

                      backgroundColor: Colors.white.withValues(alpha: 0.9),

                      backgroundImage:
                          usuario.foto != null && usuario.foto!.isNotEmpty
                          ? NetworkImage(usuario.foto!)
                          : null,

                      child: usuario.foto == null || usuario.foto!.isEmpty
                          ? Text(
                              usuario.nombre.isNotEmpty
                                  ? usuario.nombre[0].toUpperCase()
                                  : "?",

                              style: const TextStyle(
                                fontSize: 30,

                                fontWeight: FontWeight.bold,

                                color: Color(0xFF7A45F8),
                              ),
                            )
                          : null,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "${usuario.nombre} ${usuario.apellido ?? ""}",

                      style: const TextStyle(
                        color: Colors.white,

                        fontSize: 18,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      usuario.email,

                      style: const TextStyle(
                        color: Colors.white70,

                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              _itemMenu(
                context,

                pagina: 0,

                icono: Icons.home_outlined,

                titulo: language.tr('home'),
              ),

              _itemMenu(
                context,

                pagina: 3,

                icono: Icons.groups_outlined,

                titulo: language.tr('myCircles'),
              ),

              Divider(color: colors.outlineVariant),

              _itemMenu(
                context,

                pagina: 6,

                icono: Icons.event_outlined,

                titulo: language.tr('events'),
              ),

              _itemMenu(
                context,

                pagina: 7,

                icono: Icons.folder_outlined,

                titulo: language.tr('materials'),
              ),

              _itemMenu(
                context,

                pagina: 8,

                icono: Icons.attach_money,

                titulo: language.tr('expenses'),
              ),

              // NUEVO SENSOR
              _itemMenu(
                context,

                pagina: 10,

                icono: Icons.sensors_outlined,

                titulo: language.tr('sensors'),
              ),

              Divider(color: colors.outlineVariant),

              _itemMenu(
                context,

                pagina: 9,

                icono: Icons.settings_outlined,

                titulo: language.tr('settings'),
              ),

              ListTile(
                leading: Icon(Icons.logout, color: colors.error),

                title: Text(language.tr('logout')),

                onTap: () async {
                  final confirmar = await showDialog<bool>(
                    context: context,

                    builder: (_) {
                      return AlertDialog(
                        title: Text(language.tr('logout')),

                        content: Text(language.tr('logoutQuestion')),

                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),

                            child: Text(language.tr('cancel')),
                          ),

                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),

                            child: Text(language.tr('logout')),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmar != true) {
                    return;
                  }

                  final auth = AuthService();

                  await auth.logout();

                  if (!context.mounted) {
                    return;
                  }

                  Navigator.pushAndRemoveUntil(
                    context,

                    MaterialPageRoute(builder: (_) => const LoginPage()),

                    (route) => false,
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemMenu(
    BuildContext context, {

    required int pagina,

    required IconData icono,

    required String titulo,
  }) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return ListTile(
      selected: paginaActual == pagina,

      selectedTileColor: colors.primary.withValues(alpha: 0.12),

      leading: Icon(
        icono,

        color: paginaActual == pagina
            ? colors.primary
            : colors.onSurfaceVariant,
      ),

      title: Text(
        titulo,

        style: TextStyle(
          color: paginaActual == pagina ? colors.primary : colors.onSurface,

          fontWeight: paginaActual == pagina
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),

      onTap: () => onCambiarPagina(pagina),
    );
  }
}
