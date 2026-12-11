import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/language/language_provider.dart';
import '../../../core/theme/theme_provider.dart';

class ConfiguracionPage extends StatelessWidget {
  const ConfiguracionPage({super.key});

  String _obtenerNombreTema(ThemeMode themeMode, LanguageProvider language) {
    switch (themeMode) {
      case ThemeMode.light:
        return language.t('light');

      case ThemeMode.dark:
        return language.t('dark');

      case ThemeMode.system:
        return language.t('system');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final languageProvider = context.watch<LanguageProvider>();

    final theme = Theme.of(context);

    final temaActual = _obtenerNombreTema(
      themeProvider.themeMode,
      languageProvider,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              _construirSeccion(
                context,

                titulo: languageProvider.t('appearance'),

                icono: Icons.palette_outlined,

                children: [
                  ListTile(
                    leading: const Icon(Icons.dark_mode_outlined),

                    title: Text(languageProvider.t('appTheme')),

                    subtitle: Text(temaActual),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () {
                      _mostrarSelectorTema(
                        context,
                        themeProvider,
                        languageProvider,
                      );
                    },
                  ),
                ],
              ),

              _construirSeccion(
                context,

                titulo: languageProvider.t('language'),

                icono: Icons.language_outlined,

                children: [
                  ListTile(
                    leading: const Icon(Icons.translate),

                    title: Text(languageProvider.t('appLanguage')),

                    subtitle: Text(languageProvider.nombreIdioma),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () {
                      _mostrarSelectorIdioma(context, languageProvider);
                    },
                  ),
                ],
              ),

              _construirSeccion(
                context,

                titulo: languageProvider.t('permissions'),

                icono: Icons.security_outlined,

                children: [
                  _construirOpcion(
                    icono: Icons.camera_alt_outlined,

                    titulo: languageProvider.t('camera'),

                    subtitulo: languageProvider.t('cameraDescription'),
                  ),

                  _construirOpcion(
                    icono: Icons.location_on_outlined,

                    titulo: languageProvider.t('location'),

                    subtitulo: languageProvider.t('locationDescription'),
                  ),

                  _construirOpcion(
                    icono: Icons.notifications_outlined,

                    titulo: languageProvider.t('notificationsPermission'),

                    subtitulo: languageProvider.t('notificationsDescription'),
                  ),
                ],
              ),

              _construirSeccion(
                context,

                titulo: languageProvider.t('data'),

                icono: Icons.storage_outlined,

                children: [
                  _construirOpcion(
                    icono: Icons.cleaning_services_outlined,

                    titulo: languageProvider.t('clearCache'),

                    subtitulo: languageProvider.t('clearCacheDescription'),
                  ),
                ],
              ),

              _construirSeccion(
                context,

                titulo: languageProvider.t('help'),

                icono: Icons.help_outline,

                children: [
                  _construirOpcion(
                    icono: Icons.support_agent_outlined,

                    titulo: languageProvider.t('support'),

                    subtitulo: languageProvider.t('supportDescription'),
                  ),
                ],
              ),

              _construirSeccion(
                context,

                titulo: languageProvider.t('about'),

                icono: Icons.info_outline,

                children: [
                  _construirOpcion(
                    icono: Icons.apps_outlined,

                    titulo: languageProvider.t('version'),

                    subtitulo: 'NexusMeet 1.0.0',
                  ),

                  _construirOpcion(
                    icono: Icons.code_outlined,

                    titulo: languageProvider.t('developedBy'),

                    subtitulo: languageProvider.t('team'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarSelectorTema(
    BuildContext context,

    ThemeProvider provider,

    LanguageProvider language,
  ) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,

      backgroundColor: theme.colorScheme.surface,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Padding(
              padding: const EdgeInsets.all(20),

              child: Text(
                language.t('appTheme'),

                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            RadioListTile<ThemeMode>(
              value: ThemeMode.light,

              groupValue: provider.themeMode,

              title: Text(language.t('light')),

              onChanged: (value) {
                if (value != null) {
                  provider.cambiarTema(value);

                  Navigator.pop(context);
                }
              },
            ),

            RadioListTile<ThemeMode>(
              value: ThemeMode.dark,

              groupValue: provider.themeMode,

              title: Text(language.t('dark')),

              onChanged: (value) {
                if (value != null) {
                  provider.cambiarTema(value);

                  Navigator.pop(context);
                }
              },
            ),

            RadioListTile<ThemeMode>(
              value: ThemeMode.system,

              groupValue: provider.themeMode,

              title: Text(language.t('system')),

              onChanged: (value) {
                if (value != null) {
                  provider.cambiarTema(value);

                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _mostrarSelectorIdioma(BuildContext context, LanguageProvider provider) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,

      backgroundColor: theme.colorScheme.surface,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Padding(
              padding: const EdgeInsets.all(20),

              child: Text(
                provider.t('selectLanguage'),

                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ESPAÑOL
            RadioListTile<String>(
              value: 'es',

              groupValue: provider.languageCode,

              title: Text(provider.t('spanish')),

              onChanged: (value) async {
                if (value != null) {
                  await provider.cambiarIdioma(value);

                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                }
              },
            ),

            // INGLES
            RadioListTile<String>(
              value: 'en',

              groupValue: provider.languageCode,

              title: Text(provider.t('english')),

              onChanged: (value) async {
                if (value != null) {
                  await provider.cambiarIdioma(value);

                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                }
              },
            ),

            // QUECHUA
            RadioListTile<String>(
              value: 'qu',

              groupValue: provider.languageCode,

              title: Text(provider.t('quechua')),

              onChanged: (value) async {
                if (value != null) {
                  await provider.cambiarIdioma(value);

                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                }
              },
            ),

            // AIMARA
            RadioListTile<String>(
              value: 'ay',

              groupValue: provider.languageCode,

              title: Text(provider.t('aimara')),

              onChanged: (value) async {
                if (value != null) {
                  await provider.cambiarIdioma(value);

                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                }
              },
            ),

            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  Widget _construirOpcion({
    required IconData icono,

    required String titulo,

    required String subtitulo,
  }) {
    return ListTile(
      leading: Icon(icono),

      title: Text(titulo),

      subtitle: Text(subtitulo),

      trailing: const Icon(Icons.chevron_right),
    );
  }

  Widget _construirSeccion(
    BuildContext context, {

    required String titulo,

    required IconData icono,

    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 18),

      elevation: 0,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Column(
        children: [
          ListTile(
            leading: Icon(icono, color: colors.primary),

            title: Text(
              titulo,

              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Divider(height: 1, color: colors.outlineVariant),

          ...children,
        ],
      ),
    );
  }
}
