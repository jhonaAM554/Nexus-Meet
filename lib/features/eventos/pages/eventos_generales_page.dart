import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../models/evento_model.dart';

import '../../../services/circulo_service.dart';
import '../../../services/evento_service.dart';

import '../../circulos/pages/eventos_page.dart';

class _EventoGeneral {
  final EventoModel evento;
  final CirculoModel circulo;

  const _EventoGeneral({
    required this.evento,
    required this.circulo,
  });
}

class EventosGeneralesPage extends StatefulWidget {
  const EventosGeneralesPage({super.key});

  @override
  State<EventosGeneralesPage> createState() =>
      _EventosGeneralesPageState();
}

class _EventosGeneralesPageState
    extends State<EventosGeneralesPage> {
  final CirculoService _circuloService =
      const CirculoService();

  final EventoService _eventoService =
      const EventoService();

  late Future<List<_EventoGeneral>> _eventosFuture;

  @override
  void initState() {
    super.initState();

    _eventosFuture = _cargarEventos();
  }

  Future<List<_EventoGeneral>> _cargarEventos() async {
    final circulos =
        await _circuloService.getCirculos();

    final List<_EventoGeneral> resultado = [];

    for (final circulo in circulos) {
      try {
        final eventos =
            await _eventoService.getEventos(
          circulo.id,
        );

        for (final evento in eventos) {
          resultado.add(
            _EventoGeneral(
              evento: evento,
              circulo: circulo,
            ),
          );
        }
      } catch (e) {
        debugPrint(
          'Error cargando eventos del círculo '
          '${circulo.id}: $e',
        );
      }
    }

    resultado.sort((a, b) {
      final fechaA =
          a.evento.fechaHora;

      final fechaB =
          b.evento.fechaHora;

      if (fechaA == null &&
          fechaB == null) {
        return 0;
      }

      if (fechaA == null) {
        return 1;
      }

      if (fechaB == null) {
        return -1;
      }

      return fechaA.compareTo(fechaB);
    });

    return resultado;
  }

  Future<void> _recargar() async {
    final nuevoFuture =
        _cargarEventos();

    setState(() {
      _eventosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Scaffold(
      backgroundColor:
          theme.scaffoldBackgroundColor,
      body: FutureBuilder<List<_EventoGeneral>>(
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
              snapshot.error,
            );
          }

          final eventos =
              snapshot.data ?? [];

          final proximos = eventos.where((item) {
            final fechaHora =
                item.evento.fechaHora;

            if (fechaHora == null) {
              return false;
            }

            return !fechaHora.isBefore(
              DateTime.now(),
            );
          }).toList();

          final pasados = eventos.where((item) {
            final fechaHora =
                item.evento.fechaHora;

            if (fechaHora == null) {
              return false;
            }

            return fechaHora.isBefore(
              DateTime.now(),
            );
          }).toList();

          if (eventos.isEmpty) {
            return _estadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                35,
              ),
              children: [
                _encabezado(
                  context,
                  proximos.length,
                  eventos.length,
                ),

                const SizedBox(height: 28),

                if (proximos.isNotEmpty) ...[
                  Text(
                    'Próximos eventos',
                    style: theme
                        .textTheme.titleLarge
                        ?.copyWith(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  ...proximos.map(
                    (item) => Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: _tarjetaEvento(
                        context,
                        item,
                        esPasado: false,
                      ),
                    ),
                  ),
                ] else ...[
                  _sinProximos(context),
                ],

                if (pasados.isNotEmpty) ...[
                  const SizedBox(height: 28),

                  Text(
                    'Eventos anteriores',
                    style: theme
                        .textTheme.titleLarge
                        ?.copyWith(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  ...pasados.reversed.map(
                    (item) => Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: _tarjetaEvento(
                        context,
                        item,
                        esPasado: true,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _encabezado(
    BuildContext context,
    int proximos,
    int total,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary,
            colors.primaryContainer,
          ],
          begin:
              Alignment.topLeft,
          end:
              Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: colors
                  .surface
                  .withValues(alpha: 0.20),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Icon(
              Icons
                  .event_available_rounded,
              size: 32,
              color:
                  colors.onPrimary,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Todos tus eventos',
                  style: theme
                      .textTheme.titleLarge
                      ?.copyWith(
                    color:
                        colors.onPrimary,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '$proximos próximos de $total en total',
                  style: theme
                      .textTheme.bodyMedium
                      ?.copyWith(
                    color: colors
                        .onPrimary
                        .withValues(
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

  Widget _tarjetaEvento(
    BuildContext context,
    _EventoGeneral item, {
    required bool esPasado,
  }) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final evento =
        item.evento;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color:
          colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  EventosPage(
                circuloId:
                    item.circulo.id,
              ),
            ),
          );

          await _recargar();
        },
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
                  color: esPasado
                      ? colors
                          .surfaceContainerHighest
                      : colors
                          .primaryContainer,
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
                child: Icon(
                  _iconoTipo(
                    evento.tipo,
                  ),
                  color: esPasado
                      ? colors
                          .onSurfaceVariant
                      : colors
                          .onPrimaryContainer,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      evento.titulo,
                      style: theme
                          .textTheme.titleMedium
                          ?.copyWith(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      item.circulo.nombre,
                      style: theme
                          .textTheme.bodyMedium
                          ?.copyWith(
                        color:
                            colors.primary,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      children: [
                        _dato(
                          context,
                          Icons
                              .calendar_today_rounded,
                          _formatearFecha(
                            evento.fecha,
                          ),
                        ),
                        _dato(
                          context,
                          Icons
                              .access_time_rounded,
                          evento.hora.isEmpty
                              ? 'Sin hora'
                              : evento.hora,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration:
                              BoxDecoration(
                            color: esPasado
                                ? colors
                                    .surfaceContainerHighest
                                : colors
                                    .secondaryContainer,
                            borderRadius:
                                BorderRadius.circular(
                              20,
                            ),
                          ),
                          child: Text(
                            esPasado
                                ? 'Finalizado'
                                : _nombreTipo(
                                    evento.tipo,
                                  ),
                            style: theme
                                .textTheme.labelSmall,
                          ),
                        ),

                        const Spacer(),

                        Icon(
                          Icons
                              .arrow_forward_ios_rounded,
                          size: 16,
                          color: colors
                              .onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dato(
    BuildContext context,
    IconData icono,
    String texto,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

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

  Widget _sinProximos(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color:
            colors.surfaceContainer,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons
                .event_busy_rounded,
            size: 55,
            color: colors.primary,
          ),

          const SizedBox(height: 12),

          Text(
            'No tienes eventos próximos',
            style: theme
                .textTheme.titleMedium
                ?.copyWith(
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Los nuevos eventos creados en tus círculos aparecerán aquí.',
            textAlign:
                TextAlign.center,
            style: theme
                .textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _estadoVacio(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _recargar,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 140),

          Icon(
            Icons
                .event_note_rounded,
            size: 85,
            color: colors.primary,
          ),

          const SizedBox(height: 20),

          Text(
            'No hay eventos',
            textAlign:
                TextAlign.center,
            style: theme
                .textTheme.titleLarge
                ?.copyWith(
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Los eventos creados en tus círculos aparecerán aquí.',
            textAlign:
                TextAlign.center,
            style: theme
                .textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: OutlinedButton.icon(
              onPressed: _recargar,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label:
                  const Text('Actualizar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _estadoError(
    BuildContext context,
    Object? error,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 75,
              color: colors.error,
            ),

            const SizedBox(height: 18),

            Text(
              'No se pudieron cargar los eventos',
              textAlign:
                  TextAlign.center,
              style: theme
                  .textTheme.titleLarge
                  ?.copyWith(
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              error
                      ?.toString()
                      .replaceFirst(
                        'Exception: ',
                        '',
                      ) ??
                  'Ocurrió un error inesperado.',
              textAlign:
                  TextAlign.center,
              maxLines: 3,
              overflow:
                  TextOverflow.ellipsis,
              style: theme
                  .textTheme.bodyMedium
                  ?.copyWith(
                color: colors
                    .onSurfaceVariant,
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
}