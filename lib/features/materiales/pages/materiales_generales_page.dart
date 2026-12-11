import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../models/material_model.dart';

import '../../../services/circulo_service.dart';
import '../../../services/material_service.dart';

import '../../circulos/pages/materiales_page.dart';

class _MaterialGeneral {
  final MaterialModel material;
  final CirculoModel circulo;

  const _MaterialGeneral({
    required this.material,
    required this.circulo,
  });
}

class MaterialesGeneralesPage extends StatefulWidget {
  const MaterialesGeneralesPage({super.key});

  @override
  State<MaterialesGeneralesPage> createState() =>
      _MaterialesGeneralesPageState();
}

class _MaterialesGeneralesPageState
    extends State<MaterialesGeneralesPage> {
  final CirculoService _circuloService =
      const CirculoService();

  final MaterialService _materialService =
      const MaterialService();

  late Future<List<_MaterialGeneral>> _materialesFuture;

  @override
  void initState() {
    super.initState();

    _materialesFuture = _cargarMateriales();
  }

  Future<List<_MaterialGeneral>> _cargarMateriales() async {
    final circulos =
        await _circuloService.getCirculos();

    final List<_MaterialGeneral> resultado = [];

    for (final circulo in circulos) {
      try {
        final materiales =
            await _materialService.getMateriales(
          circulo.id,
        );

        for (final material in materiales) {
          resultado.add(
            _MaterialGeneral(
              material: material,
              circulo: circulo,
            ),
          );
        }
      } catch (e) {
        debugPrint(
          'Error cargando materiales del círculo '
          '${circulo.id}: $e',
        );
      }
    }

    resultado.sort(
      (a, b) => a.material.nombreArchivo
          .toLowerCase()
          .compareTo(
            b.material.nombreArchivo.toLowerCase(),
          ),
    );

    return resultado;
  }

  Future<void> _recargar() async {
    final nuevoFuture = _cargarMateriales();

    setState(() {
      _materialesFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _mensajeError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('DioException: ', '');
  }

  IconData _iconoArchivo(String tipo) {
    final texto = tipo.toLowerCase();

    if (texto.contains('pdf')) {
      return Icons.picture_as_pdf_rounded;
    }

    if (texto.contains('doc')) {
      return Icons.description_rounded;
    }

    if (texto.contains('xls')) {
      return Icons.table_chart_rounded;
    }

    if (texto.contains('ppt')) {
      return Icons.slideshow_rounded;
    }

    if (texto.contains('zip') ||
        texto.contains('rar')) {
      return Icons.folder_zip_rounded;
    }

    if (texto.contains('jpg') ||
        texto.contains('jpeg') ||
        texto.contains('png') ||
        texto.contains('webp')) {
      return Icons.image_rounded;
    }

    return Icons.insert_drive_file_rounded;
  }

  Future<void> _abrirCirculo(
    _MaterialGeneral item,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaterialesPage(
          circuloId: item.circulo.id,
        ),
      ),
    );

    if (!mounted) return;

    await _recargar();
  }

  Widget _etiqueta(
    BuildContext context,
    String texto,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _encabezado(
    BuildContext context,
    List<_MaterialGeneral> materiales,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final circulosConMateriales = materiales
        .map((item) => item.circulo.id)
        .toSet()
        .length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary,
            colors.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: colors.surface.withValues(
                alpha: 0.20,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.folder_copy_rounded,
              size: 32,
              color: colors.onPrimary,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Todos tus materiales',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${materiales.length} '
                  '${materiales.length == 1 ? 'archivo' : 'archivos'} '
                  'en $circulosConMateriales '
                  '${circulosConMateriales == 1 ? 'círculo' : 'círculos'}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary.withValues(
                      alpha: 0.85,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaMaterial(
    BuildContext context,
    _MaterialGeneral item,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final material = item.material;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _abrirCirculo(item),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _iconoArchivo(
                    material.tipoArchivo,
                  ),
                  size: 29,
                  color: colors.onPrimaryContainer,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.nombreArchivo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 16,
                          color: colors.primary,
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            item.circulo.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                theme.textTheme.bodyMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _etiqueta(
                          context,
                          material.extension.isEmpty
                              ? 'ARCHIVO'
                              : material.extension,
                        ),
                        _etiqueta(
                          context,
                          material.tamanoFormateado,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoVacio(
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _recargar,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 130),

          Icon(
            Icons.folder_open_rounded,
            size: 85,
            color: colors.primary,
          ),

          const SizedBox(height: 20),

          Text(
            'No tienes materiales',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Los archivos compartidos en tus círculos aparecerán aquí.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 22),

          Center(
            child: FilledButton.icon(
              onPressed: _recargar,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label: const Text('Actualizar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _estadoError(
    BuildContext context,
    Object error,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 75,
              color: colors.error,
            ),

            const SizedBox(height: 18),

            Text(
              'No se pudieron cargar los materiales',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _mensajeError(error),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: _recargar,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FutureBuilder<List<_MaterialGeneral>>(
        future: _materialesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _estadoError(
              context,
              snapshot.error!,
            );
          }

          final materiales = snapshot.data ?? [];

          if (materiales.isEmpty) {
            return _estadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.separated(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                35,
              ),
              itemCount: materiales.length + 1,
              separatorBuilder: (_, __) {
                return const SizedBox(height: 12);
              },
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding:
                        const EdgeInsets.only(bottom: 14),
                    child: _encabezado(
                      context,
                      materiales,
                    ),
                  );
                }

                final item = materiales[index - 1];

                return _tarjetaMaterial(
                  context,
                  item,
                );
              },
            ),
          );
        },
      ),
    );
  }
}