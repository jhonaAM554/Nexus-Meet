import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../../models/material_model.dart';
import '../../../services/material_service.dart';

class MaterialesPage extends StatefulWidget {
  final int circuloId;

  const MaterialesPage({
    super.key,
    required this.circuloId,
  });

  @override
  State<MaterialesPage> createState() => _MaterialesPageState();
}

class _MaterialesPageState extends State<MaterialesPage> {
  final MaterialService _service = const MaterialService();

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  late Future<List<MaterialModel>> _materialesFuture;

  bool _subiendo = false;
  int? _descargandoId;

  @override
  void initState() {
    super.initState();
    _materialesFuture =
        _service.getMateriales(widget.circuloId);
  }

  Future<void> _recargar() async {
    final nuevoFuture =
        _service.getMateriales(widget.circuloId);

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

  Future<void> _subirArchivo() async {
    if (_subiendo) return;

    final resultado =
        await FilePicker.platform.pickFiles();

    if (resultado == null ||
        resultado.files.single.path == null) {
      return;
    }

    setState(() {
      _subiendo = true;
    });

    try {
      final token =
          await _storage.read(key: 'jwt_token');

      if (token == null || token.isEmpty) {
        throw Exception('Sesión no encontrada');
      }

      await _service.subirMaterial(
        circuloId: widget.circuloId,
        archivo:
            File(resultado.files.single.path!),
        token: token,
      );

      if (!mounted) return;

      await _recargar();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Archivo subido correctamente'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_mensajeError(e)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _subiendo = false;
        });
      }
    }
  }

  Future<File> _descargarArchivo(
    MaterialModel material, {
    bool sobrescribir = false,
  }) async {
    final directorio =
        await getApplicationDocumentsDirectory();

    final nombreSeguro =
        material.nombreArchivo.replaceAll(
      RegExp(r'[\\/:*?"<>|]'),
      '_',
    );

    final ruta =
        '${directorio.path}/$nombreSeguro';

    final archivo = File(ruta);

    if (sobrescribir || !await archivo.exists()) {
      await Dio().download(
        material.urlArchivo,
        ruta,
      );
    }

    return archivo;
  }

  Future<void> _abrirArchivo(
    MaterialModel material,
  ) async {
    if (_descargandoId != null) return;

    try {
      setState(() {
        _descargandoId = material.id;
      });

      final archivo =
          await _descargarArchivo(material);

      final resultado =
          await OpenFilex.open(archivo.path);

      if (!mounted) return;

      if (resultado.type != ResultType.done) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              resultado.message.isEmpty
                  ? 'No se pudo abrir el archivo'
                  : resultado.message,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error abriendo archivo: ${_mensajeError(e)}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _descargandoId = null;
        });
      }
    }
  }

  Future<void> _guardarArchivo(
    MaterialModel material,
  ) async {
    if (_descargandoId != null) return;

    try {
      setState(() {
        _descargandoId = material.id;
      });

      final archivo = await _descargarArchivo(
        material,
        sobrescribir: true,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Archivo guardado en:\n${archivo.path}',
          ),
          action: SnackBarAction(
            label: 'Abrir',
            onPressed: () {
              OpenFilex.open(archivo.path);
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error descargando archivo: ${_mensajeError(e)}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _descargandoId = null;
        });
      }
    }
  }

  Future<void> _eliminarMaterial(
    MaterialModel material,
  ) async {
    final confirmar =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text('Eliminar material'),
          content: Text(
            '¿Eliminar ${material.nombreArchivo}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
                  const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor:
                    Theme.of(context)
                        .colorScheme
                        .error,
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child:
                  const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      await _service.eliminarMaterial(
        material.id,
      );

      if (!mounted) return;

      await _recargar();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Material eliminado'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_mensajeError(e)),
        ),
      );
    }
  }

  IconData _icono(String tipo) {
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

  void _menuMaterial(
    MaterialModel material,
  ) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (bottomContext) {
        final colors =
            Theme.of(context).colorScheme;

        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.open_in_new_rounded,
                ),
                title:
                    const Text('Abrir archivo'),
                subtitle: const Text(
                  'Descargar y abrir el archivo',
                ),
                onTap: () {
                  Navigator.pop(bottomContext);
                  _abrirArchivo(material);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.download_rounded,
                ),
                title:
                    const Text('Descargar'),
                subtitle: const Text(
                  'Guardar el archivo en el dispositivo',
                ),
                onTap: () {
                  Navigator.pop(bottomContext);
                  _guardarArchivo(material);
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: colors.error,
                ),
                title: Text(
                  'Eliminar material',
                  style: TextStyle(
                    color: colors.error,
                  ),
                ),
                onTap: () {
                  Navigator.pop(bottomContext);
                  _eliminarMaterial(material);
                },
              ),
            ],
          ),
        );
      },
    );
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
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: theme.textTheme.labelSmall
            ?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _tarjetaMaterial(
    BuildContext context,
    MaterialModel material,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final descargando =
        _descargandoId == material.id;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: descargando
            ? null
            : () =>
                _abrirArchivo(material),
        child: Padding(
          padding:
              const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color:
                      colors.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: Icon(
                  _icono(
                    material.tipoArchivo,
                  ),
                  color:
                      colors.onPrimaryContainer,
                  size: 28,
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
                      overflow:
                          TextOverflow.ellipsis,
                      style: theme
                          .textTheme.titleMedium
                          ?.copyWith(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _etiqueta(
                          context,
                          material.extension
                                  .isEmpty
                              ? 'ARCHIVO'
                              : material
                                  .extension,
                        ),
                        _etiqueta(
                          context,
                          material
                              .tamanoFormateado,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (descargando)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                IconButton(
                  tooltip: 'Opciones',
                  onPressed: () {
                    _menuMaterial(material);
                  },
                  icon: const Icon(
                    Icons.more_vert_rounded,
                  ),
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
        padding:
            const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 110),
          Icon(
            Icons.folder_open_rounded,
            size: 85,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'No hay materiales',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sube documentos, imágenes o recursos para compartirlos con el círculo.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton.icon(
              onPressed: _subiendo
                  ? null
                  : _subirArchivo,
              icon: const Icon(
                Icons.upload_file_rounded,
              ),
              label:
                  const Text('Subir archivo'),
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
        padding:
            const EdgeInsets.all(24),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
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
              style: theme.textTheme.titleLarge
                  ?.copyWith(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _mensajeError(error),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow:
                  TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(
                color:
                    colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _recargar,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label:
                  const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor:
          theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            theme.scaffoldBackgroundColor,
        foregroundColor:
            colors.onSurface,
        title: Text(
          'Materiales',
          style: theme.textTheme.titleLarge
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _subiendo
                ? null
                : _recargar,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed:
            _subiendo ? null : _subirArchivo,
        icon: _subiendo
            ? const SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(
                Icons.upload_file_rounded,
              ),
        label: Text(
          _subiendo
              ? 'Subiendo...'
              : 'Subir archivo',
        ),
      ),
      body:
          FutureBuilder<List<MaterialModel>>(
        future: _materialesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _estadoError(
              context,
              snapshot.error!,
            );
          }

          final materiales =
              snapshot.data ?? [];

          if (materiales.isEmpty) {
            return _estadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.separated(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(
                20,
                16,
                20,
                100,
              ),
              itemCount:
                  materiales.length + 1,
              separatorBuilder: (_, __) {
                return const SizedBox(
                  height: 12,
                );
              },
              itemBuilder:
                  (context, index) {
                if (index == 0) {
                  return Container(
                    padding:
                        const EdgeInsets.all(
                      18,
                    ),
                    decoration:
                        BoxDecoration(
                      color: colors
                          .primaryContainer,
                      borderRadius:
                          BorderRadius
                              .circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons
                              .folder_copy_rounded,
                          size: 34,
                          color: colors
                              .onPrimaryContainer,
                        ),
                        const SizedBox(
                          width: 14,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                '${materiales.length} ${materiales.length == 1 ? 'archivo' : 'archivos'}',
                                style: theme
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color: colors
                                      .onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Text(
                                'Recursos compartidos del círculo',
                                style: theme
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                  color: colors
                                      .onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final material =
                    materiales[index - 1];

                return _tarjetaMaterial(
                  context,
                  material,
                );
              },
            ),
          );
        },
      ),
    );
  }
}