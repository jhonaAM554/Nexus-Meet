import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/mensaje_model.dart';
import '../../../models/usuario_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/mensaje_service.dart';

class ChatPage extends StatefulWidget {
  final int circuloId;

  const ChatPage({
    super.key,
    required this.circuloId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final MensajeService _mensajeService =
      const MensajeService();

  final AuthService _authService = AuthService();

  final ImagePicker _picker = ImagePicker();

  final TextEditingController _controller =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  late Future<List<MensajeModel>> _mensajesFuture;
  late Future<UsuarioModel> _usuarioFuture;

  bool _enviandoTexto = false;
  bool _subiendoArchivo = false;

  int? _mensajeSeleccionadoId;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  void _cargarDatos() {
    _mensajesFuture =
        _mensajeService.getMensajes(widget.circuloId);

    _usuarioFuture =
        _authService.obtenerUsuarioActual();
  }

  Future<void> _recargarMensajes() async {
    final nuevoFuture =
        _mensajeService.getMensajes(widget.circuloId);

    setState(() {
      _mensajesFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _mensajeError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '');
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _enviarTexto() async {
    final texto = _controller.text.trim();

    if (texto.isEmpty ||
        _enviandoTexto ||
        _subiendoArchivo) {
      return;
    }

    setState(() {
      _enviandoTexto = true;
    });

    _controller.clear();

    try {
      await _mensajeService.enviarMensaje(
        widget.circuloId,
        texto,
      );

      if (!mounted) return;

      await _recargarMensajes();
    } catch (e) {
      if (!mounted) return;

      _controller.text = texto;
      _controller.selection =
          TextSelection.fromPosition(
        TextPosition(
          offset: _controller.text.length,
        ),
      );

      _mostrarMensaje(
        'Error al enviar: ${_mensajeError(e)}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _enviandoTexto = false;
        });
      }
    }
  }

  Future<void> _enviarArchivo({
    required File archivo,
    required String tipo,
  }) async {
    if (_subiendoArchivo || _enviandoTexto) return;

    setState(() {
      _subiendoArchivo = true;
    });

    try {
      await _mensajeService.enviarArchivo(
        circuloId: widget.circuloId,
        archivo: archivo,
        tipo: tipo,
      );

      if (!mounted) return;

      await _recargarMensajes();

      if (!mounted) return;

      _mostrarMensaje(
        tipo == 'imagen'
            ? 'Imagen enviada'
            : 'Archivo enviado',
      );
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        'Error al subir archivo: ${_mensajeError(e)}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _subiendoArchivo = false;
        });
      }
    }
  }

  Future<void> _subirImagen(
    ImageSource source,
  ) async {
    if (source == ImageSource.camera) {
      final permiso =
          await Permission.camera.request();

      if (!permiso.isGranted) {
        _mostrarMensaje(
          'Permiso de cámara denegado',
        );
        return;
      }
    }

    final imagen = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (imagen == null) return;

    await _enviarArchivo(
      archivo: File(imagen.path),
      tipo: 'imagen',
    );
  }

  Future<void> _subirArchivo() async {
    final resultado =
        await FilePicker.platform.pickFiles();

    if (resultado == null ||
        resultado.files.single.path == null) {
      return;
    }

    await _enviarArchivo(
      archivo:
          File(resultado.files.single.path!),
      tipo: 'archivo',
    );
  }

  void _mostrarMenuArchivos() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (bottomContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                ),
                title:
                    const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(bottomContext);

                  _subirImagen(
                    ImageSource.camera,
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.image_outlined,
                ),
                title:
                    const Text('Galería'),
                onTap: () {
                  Navigator.pop(bottomContext);

                  _subirImagen(
                    ImageSource.gallery,
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.attach_file_rounded,
                ),
                title:
                    const Text('Archivo'),
                onTap: () {
                  Navigator.pop(bottomContext);
                  _subirArchivo();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _eliminarMensaje(
    MensajeModel mensaje,
  ) async {
    final confirmar =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text('Eliminar mensaje'),
          content: const Text(
            '¿Deseas eliminar este mensaje?',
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
      await _mensajeService.eliminarMensaje(
        mensaje.id,
      );

      if (!mounted) return;

      await _recargarMensajes();

      if (!mounted) return;

      _mostrarMensaje('Mensaje eliminado');
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        'No se pudo eliminar: ${_mensajeError(e)}',
      );
    }
  }

  Future<void> _abrirArchivoUrl(
    String url,
  ) async {
    final uri = Uri.tryParse(url);

    if (uri == null) {
      _mostrarMensaje('URL no válida');
      return;
    }

    final disponible = await canLaunchUrl(uri);

    if (!disponible) {
      _mostrarMensaje(
        'No se pudo abrir el archivo',
      );
      return;
    }

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  void _abrirImagenCompleta(
    String url,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Image.network(
                        url,
                        fit: BoxFit.contain,
                        loadingBuilder:
                            (
                              context,
                              child,
                              progress,
                            ) {
                          if (progress == null) {
                            return child;
                          }

                          return const Center(
                            child:
                                CircularProgressIndicator(),
                          );
                        },
                        errorBuilder:
                            (_, __, ___) {
                          return const Icon(
                            Icons.broken_image_rounded,
                            color: Colors.white,
                            size: 70,
                          );
                        },
                      ),
                    ),
                  ),
                  Align(
                    alignment:
                        Alignment.topRight,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatearHora(DateTime? fecha) {
    if (fecha == null) return '';

    final local = fecha.toLocal();

    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return '';

    final local = fecha.toLocal();
    final hoy = DateTime.now();

    final esHoy =
        local.year == hoy.year &&
        local.month == hoy.month &&
        local.day == hoy.day;

    if (esHoy) {
      return _formatearHora(fecha);
    }

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')} '
        '${_formatearHora(fecha)}';
  }

  Widget _contenidoMensaje(
    BuildContext context,
    MensajeModel mensaje,
    bool esMio,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final colorTexto =
        esMio ? colors.onPrimary : colors.onSurface;

    if (mensaje.esImagen &&
        mensaje.archivoUrl != null) {
      return GestureDetector(
        onTap: () {
          _abrirImagenCompleta(
            mensaje.archivoUrl!,
          );
        },
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(16),
          child: SizedBox(
            width: 220,
            height: 220,
            child: Image.network(
              mensaje.archivoUrl!,
              fit: BoxFit.cover,
              loadingBuilder:
                  (
                    context,
                    child,
                    progress,
                  ) {
                if (progress == null) {
                  return child;
                }

                return Container(
                  alignment: Alignment.center,
                  color:
                      colors.surfaceContainerHighest,
                  child:
                      const CircularProgressIndicator(),
                );
              },
              errorBuilder: (_, __, ___) {
                return Container(
                  alignment: Alignment.center,
                  color:
                      colors.surfaceContainerHighest,
                  child: const Icon(
                    Icons.broken_image_rounded,
                    size: 50,
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    if (mensaje.esArchivo &&
        mensaje.archivoUrl != null) {
      return InkWell(
        borderRadius:
            BorderRadius.circular(14),
        onTap: () {
          _abrirArchivoUrl(
            mensaje.archivoUrl!,
          );
        },
        child: Padding(
          padding:
              const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.insert_drive_file_rounded,
                color: colorTexto,
                size: 30,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      mensaje.nombreArchivo ??
                          'Archivo',
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorTexto,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Toca para abrir',
                      style: TextStyle(
                        color: colorTexto
                            .withValues(alpha: 0.75),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Text(
      mensaje.mensaje,
      style: TextStyle(
        color: colorTexto,
        fontSize: 15,
      ),
    );
  }

  Widget _burbujaMensaje(
    BuildContext context,
    MensajeModel mensaje,
    bool esMio,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final seleccionado =
        _mensajeSeleccionadoId == mensaje.id;

    return Align(
      alignment: esMio
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          vertical: 4,
        ),
        child: Column(
          crossAxisAlignment: esMio
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!esMio)
              Padding(
                padding:
                    const EdgeInsets.only(
                  left: 10,
                  bottom: 3,
                ),
                child: Text(
                  mensaje.usuario,
                  style: theme
                      .textTheme.labelMedium
                      ?.copyWith(
                    fontWeight:
                        FontWeight.bold,
                    color:
                        colors.onSurfaceVariant,
                  ),
                ),
              ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _mensajeSeleccionadoId =
                      seleccionado
                          ? null
                          : mensaje.id;
                });
              },
              onLongPress: esMio
                  ? () {
                      _eliminarMensaje(mensaje);
                    }
                  : null,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.of(context)
                              .size
                              .width *
                          0.76,
                ),
                padding: mensaje.esImagen
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                decoration: BoxDecoration(
                  color: esMio
                      ? colors.primary
                      : colors
                          .surfaceContainerHighest,
                  borderRadius: BorderRadius.only(
                    topLeft:
                        const Radius.circular(18),
                    topRight:
                        const Radius.circular(18),
                    bottomLeft: Radius.circular(
                      esMio ? 18 : 4,
                    ),
                    bottomRight: Radius.circular(
                      esMio ? 4 : 18,
                    ),
                  ),
                ),
                child: _contenidoMensaje(
                  context,
                  mensaje,
                  esMio,
                ),
              ),
            ),
            if (seleccionado)
              Padding(
                padding:
                    const EdgeInsets.only(
                  top: 4,
                  left: 8,
                  right: 8,
                ),
                child: Text(
                  _formatearFecha(
                    mensaje.fecha,
                  ),
                  style: theme
                      .textTheme.labelSmall
                      ?.copyWith(
                    color:
                        colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _estadoVacio(
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 80,
              color: colors.primary,
            ),
            const SizedBox(height: 18),
            Text(
              'Aún no hay mensajes',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sé la primera persona en iniciar la conversación.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(
                color:
                    colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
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
              'No se pudieron cargar los mensajes',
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
              maxLines: 3,
              overflow:
                  TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(
                color:
                    colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _recargarMensajes,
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

  Widget _barraEntrada(
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final bloqueado =
        _subiendoArchivo || _enviandoTexto;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          8,
          8,
          8,
          10,
        ),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: colors.outlineVariant,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            IconButton(
              tooltip: 'Adjuntar',
              onPressed: bloqueado
                  ? null
                  : _mostrarMenuArchivos,
              icon: const Icon(
                Icons.add_circle_outline_rounded,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !bloqueado,
                minLines: 1,
                maxLines: 5,
                textCapitalization:
                    TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText:
                      'Escribe un mensaje...',
                  filled: true,
                  fillColor:
                      colors.surfaceContainerHighest,
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(24),
                    borderSide:
                        BorderSide.none,
                  ),
                  enabledBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(24),
                    borderSide:
                        BorderSide.none,
                  ),
                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(24),
                    borderSide: BorderSide(
                      color: colors.primary,
                    ),
                  ),
                ),
                onSubmitted: (_) {
                  _enviarTexto();
                },
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 46,
              height: 46,
              child: FilledButton(
                onPressed:
                    bloqueado ? null : _enviarTexto,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: _enviandoTexto
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                      ),
              ),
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
          'Chat',
          style: theme.textTheme.titleLarge
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _recargarMensajes,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
      body: FutureBuilder<UsuarioModel>(
        future: _usuarioFuture,
        builder: (context, usuarioSnapshot) {
          if (usuarioSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (usuarioSnapshot.hasError ||
              !usuarioSnapshot.hasData) {
            return _estadoError(
              context,
              usuarioSnapshot.error ??
                  Exception(
                    'No se pudo cargar el usuario',
                  ),
            );
          }

          final usuarioActual =
              usuarioSnapshot.data!;

          return Column(
            children: [
              if (_subiendoArchivo)
                const LinearProgressIndicator(),
              Expanded(
                child:
                    FutureBuilder<List<MensajeModel>>(
                  future: _mensajesFuture,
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

                    final mensajes =
                        snapshot.data ?? [];

                    if (mensajes.isEmpty) {
                      return _estadoVacio(
                        context,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh:
                          _recargarMensajes,
                      child: ListView.builder(
                        reverse: true,
                        controller:
                            _scrollController,
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.fromLTRB(
                          12,
                          12,
                          12,
                          20,
                        ),
                        itemCount:
                            mensajes.length,
                        itemBuilder:
                            (context, index) {
                          final mensaje =
                              mensajes[index];

                          final esMio =
                              mensaje.usuarioId ==
                                  usuarioActual.id;

                          return _burbujaMensaje(
                            context,
                            mensaje,
                            esMio,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              _barraEntrada(context),
            ],
          );
        },
      ),
    );
  }
}