import 'package:flutter/material.dart';

import '../../../models/evento_model.dart';
import '../../../services/evento_service.dart';

class EventosPage extends StatefulWidget {
  final int circuloId;

  const EventosPage({
    super.key,
    required this.circuloId,
  });

  @override
  State<EventosPage> createState() =>
      _EventosPageState();
}

class _EventosPageState extends State<EventosPage> {
  final EventoService _service =
      const EventoService();

  late Future<List<EventoModel>> _eventosFuture;

  bool _creandoEvento = false;
  int? _cancelandoEventoId;

  @override
  void initState() {
    super.initState();

    _eventosFuture =
        _service.getEventos(widget.circuloId);
  }

  Future<void> _recargar() async {
    final nuevoFuture =
        _service.getEventos(widget.circuloId);

    setState(() {
      _eventosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _mensajeError(Object error) {
    final texto = error
        .toString()
        .replaceFirst('Exception: ', '');

    if (texto.contains('403') ||
        texto.toLowerCase().contains(
          'unauthorized',
        )) {
      return 'Solo un administrador del círculo puede realizar esta acción.';
    }

    return texto;
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
      ),
    );
  }

  Future<void> _abrirFormularioEvento() async {
    final creado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return _FormularioEvento(
          circuloId: widget.circuloId,
          service: _service,
        );
      },
    );

    if (creado == true) {
      await _recargar();

      if (!mounted) return;

      _mostrarMensaje(
        'Evento creado correctamente',
      );
    }
  }

  Future<void> _cancelarEvento(
    EventoModel evento,
  ) async {
    if (_cancelandoEventoId != null) return;

    final confirmar =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors =
            Theme.of(context).colorScheme;

        return AlertDialog(
          icon: Icon(
            Icons.event_busy_rounded,
            color: colors.error,
          ),
          title:
              const Text('Cancelar evento'),
          content: Text(
            '¿Deseas cancelar "${evento.titulo}"?',
            textAlign: TextAlign.center,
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
                  const Text('Volver'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor:
                    colors.error,
                foregroundColor:
                    colors.onError,
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child:
                  const Text('Cancelar evento'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    setState(() {
      _cancelandoEventoId = evento.id;
    });

    try {
      await _service.cancelarEvento(
        evento.id,
      );

      if (!mounted) return;

      await _recargar();

      if (!mounted) return;

      _mostrarMensaje(
        'Evento cancelado',
      );
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        _mensajeError(e),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cancelandoEventoId = null;
        });
      }
    }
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
          'Eventos',
          style: theme
              .textTheme.titleLarge
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _recargar,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _creandoEvento
            ? null
            : _abrirFormularioEvento,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label:
            const Text('Crear evento'),
      ),
      body: FutureBuilder<List<EventoModel>>(
        future: _eventosFuture,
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

          final eventos =
              snapshot.data ?? [];

          if (eventos.isEmpty) {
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
                  eventos.length + 1,
              separatorBuilder: (_, __) {
                return const SizedBox(
                  height: 12,
                );
              },
              itemBuilder:
                  (context, index) {
                if (index == 0) {
                  return _encabezado(
                    context,
                    eventos.length,
                  );
                }

                final evento =
                    eventos[index - 1];

                return _tarjetaEvento(
                  context,
                  evento,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _encabezado(
    BuildContext context,
    int cantidad,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:
            colors.primaryContainer,
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            Icons.event_available_rounded,
            size: 34,
            color:
                colors.onPrimaryContainer,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '$cantidad ${cantidad == 1 ? 'evento' : 'eventos'}',
                  style: theme
                      .textTheme.titleMedium
                      ?.copyWith(
                    fontWeight:
                        FontWeight.bold,
                    color: colors
                        .onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Actividades programadas del círculo',
                  style: theme
                      .textTheme.bodyMedium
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

  Widget _tarjetaEvento(
    BuildContext context,
    EventoModel evento,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final fechaTexto =
        _formatearFecha(evento.fecha);

    final fechaHora =
        evento.fechaHora;

    final esPasado =
        fechaHora != null &&
        fechaHora.isBefore(
          DateTime.now(),
        );

    final cancelando =
        _cancelandoEventoId == evento.id;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color:
          colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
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
                _iconoTipo(evento.tipo),
                color:
                    colors.onPrimaryContainer,
                size: 28,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          evento.titulo,
                          style: theme
                              .textTheme.titleMedium
                              ?.copyWith(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                      if (cancelando)
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      else
                        PopupMenuButton<String>(
                          tooltip: 'Opciones',
                          onSelected: (opcion) {
                            if (opcion ==
                                'cancelar') {
                              _cancelarEvento(
                                evento,
                              );
                            }
                          },
                          itemBuilder: (_) {
                            return [
                              const PopupMenuItem(
                                value:
                                    'cancelar',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons
                                          .event_busy_rounded,
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      'Cancelar evento',
                                    ),
                                  ],
                                ),
                              ),
                            ];
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _nombreTipo(
                      evento.tipo,
                    ),
                    style: theme
                        .textTheme.bodyMedium
                        ?.copyWith(
                      color: colors.primary,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      _datoEvento(
                        context,
                        Icons
                            .calendar_today_rounded,
                        fechaTexto,
                      ),
                      _datoEvento(
                        context,
                        Icons
                            .access_time_rounded,
                        evento.hora.isEmpty
                            ? 'Sin hora'
                            : evento.hora,
                      ),
                    ],
                  ),
                  if (esPasado) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors
                            .surfaceContainerHighest,
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: Text(
                        'Finalizado',
                        style: theme
                            .textTheme.labelSmall,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datoEvento(
    BuildContext context,
    IconData icono,
    String texto,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Icon(
          icono,
          size: 16,
          color:
              colors.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Text(
          texto,
          style: theme
              .textTheme.bodySmall
              ?.copyWith(
            color:
                colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  IconData _iconoTipo(
    String tipo,
  ) {
    switch (tipo) {
      case 'sesion_estudio':
        return Icons.menu_book_rounded;
      case 'turno_comida':
        return Icons.restaurant_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  String _nombreTipo(
    String tipo,
  ) {
    switch (tipo) {
      case 'sesion_estudio':
        return 'Sesión de estudio';
      case 'turno_comida':
        return 'Turno de comida';
      default:
        return tipo.isEmpty
            ? 'Evento'
            : tipo;
    }
  }

  String _formatearFecha(
    String fecha,
  ) {
    final valor =
        DateTime.tryParse(fecha);

    if (valor == null) {
      return fecha.isEmpty
          ? 'Sin fecha'
          : fecha;
    }

    const meses = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];

    return '${valor.day} de '
        '${meses[valor.month - 1]} de '
        '${valor.year}';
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
              Icons.event_busy_rounded,
              size: 75,
              color: colors.error,
            ),
            const SizedBox(height: 18),
            Text(
              'No se pudieron cargar los eventos',
              textAlign: TextAlign.center,
              style: theme
                  .textTheme.titleLarge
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
              style: theme
                  .textTheme.bodyMedium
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
          const SizedBox(height: 100),
          Icon(
            Icons.event_note_rounded,
            size: 85,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'No hay eventos todavía',
            textAlign: TextAlign.center,
            style: theme
                .textTheme.titleLarge
                ?.copyWith(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Los administradores pueden crear exámenes, reuniones y actividades.',
            textAlign: TextAlign.center,
            style: theme
                .textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton.icon(
              onPressed:
                  _abrirFormularioEvento,
              icon: const Icon(
                Icons.add_rounded,
              ),
              label:
                  const Text('Crear evento'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormularioEvento
    extends StatefulWidget {
  final int circuloId;
  final EventoService service;

  const _FormularioEvento({
    required this.circuloId,
    required this.service,
  });

  @override
  State<_FormularioEvento> createState() =>
      _FormularioEventoState();
}

class _FormularioEventoState
    extends State<_FormularioEvento> {
  final _formKey =
      GlobalKey<FormState>();

  final _tituloController =
      TextEditingController();

  final _descripcionController =
      TextEditingController();

  final _ubicacionController =
      TextEditingController();

  String _tipo = 'sesion_estudio';

  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  bool _guardando = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _ubicacionController.dispose();

    super.dispose();
  }

  String _mensajeError(Object error) {
    final texto = error
        .toString()
        .replaceFirst('Exception: ', '');

    if (texto.contains('403') ||
        texto.toLowerCase().contains(
          'unauthorized',
        )) {
      return 'Solo un administrador del círculo puede crear eventos.';
    }

    return texto;
  }

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate:
          _fechaSeleccionada ??
              ahora.add(
                const Duration(days: 1),
              ),
      firstDate: ahora,
      lastDate: DateTime(
        ahora.year + 5,
      ),
    );

    if (fecha == null) return;

    setState(() {
      _fechaSeleccionada = fecha;
    });
  }

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime:
          _horaSeleccionada ??
              TimeOfDay.now(),
    );

    if (hora == null) return;

    setState(() {
      _horaSeleccionada = hora;
    });
  }

  DateTime? _construirFechaHora() {
    if (_fechaSeleccionada == null ||
        _horaSeleccionada == null) {
      return null;
    }

    return DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaSeleccionada!.hour,
      _horaSeleccionada!.minute,
    );
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final fechaHora =
        _construirFechaHora();

    if (fechaHora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecciona una fecha y una hora',
          ),
        ),
      );
      return;
    }

    if (!fechaHora.isAfter(
      DateTime.now(),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La fecha del evento debe ser futura',
          ),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await widget.service.crearEvento(
        circuloId:
            widget.circuloId,
        tipo: _tipo,
        titulo:
            _tituloController.text,
        descripcion:
            _descripcionController.text,
        ubicacion:
            _ubicacionController.text,
        fechaHora: fechaHora,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _mensajeError(e),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  String _fechaTexto() {
    final fecha =
        _fechaSeleccionada;

    if (fecha == null) {
      return 'Seleccionar fecha';
    }

    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  String _horaTexto() {
    final hora =
        _horaSeleccionada;

    if (hora == null) {
      return 'Seleccionar hora';
    }

    return hora.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom:
            MediaQuery.of(context)
                .viewInsets
                .bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            20,
            0,
            20,
            24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Crear evento',
                  style: theme
                      .textTheme.headlineSmall
                      ?.copyWith(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Solo los administradores del círculo pueden crear eventos.',
                  style: theme
                      .textTheme.bodyMedium
                      ?.copyWith(
                    color:
                        colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                TextFormField(
                  controller:
                      _tituloController,
                  textCapitalization:
                      TextCapitalization
                          .sentences,
                  decoration:
                      const InputDecoration(
                    labelText: 'Título',
                    prefixIcon: Icon(
                      Icons.title_rounded,
                    ),
                  ),
                  validator: (valor) {
                    final texto =
                        valor?.trim() ?? '';

                    if (texto.isEmpty) {
                      return 'Ingresa un título';
                    }

                    if (texto.length > 150) {
                      return 'Máximo 150 caracteres';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _tipo,
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Tipo de evento',
                    prefixIcon: Icon(
                      Icons.category_rounded,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value:
                          'sesion_estudio',
                      child: Text(
                        'Sesión de estudio',
                      ),
                    ),
                    DropdownMenuItem(
                      value:
                          'turno_comida',
                      child: Text(
                        'Turno de comida',
                      ),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      _tipo = valor;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller:
                      _descripcionController,
                  textCapitalization:
                      TextCapitalization
                          .sentences,
                  minLines: 3,
                  maxLines: 5,
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Descripción',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(
                      Icons.notes_rounded,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller:
                      _ubicacionController,
                  textCapitalization:
                      TextCapitalization
                          .sentences,
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Ubicación',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                    ),
                  ),
                  validator: (valor) {
                    final texto =
                        valor?.trim() ?? '';

                    if (texto.length > 200) {
                      return 'Máximo 200 caracteres';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed:
                            _seleccionarFecha,
                        icon: const Icon(
                          Icons
                              .calendar_today_rounded,
                        ),
                        label: Text(
                          _fechaTexto(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed:
                            _seleccionarHora,
                        icon: const Icon(
                          Icons
                              .access_time_rounded,
                        ),
                        label: Text(
                          _horaTexto(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _guardando
                            ? null
                            : _guardar,
                    icon: _guardando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons
                                .event_available_rounded,
                          ),
                    label: Text(
                      _guardando
                          ? 'Creando...'
                          : 'Crear evento',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}