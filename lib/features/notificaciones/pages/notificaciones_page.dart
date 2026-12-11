import 'package:flutter/material.dart';

import '../../../models/notificacion_model.dart';
import '../../../services/notificacion_service.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  final NotificacionService _notificacionService = const NotificacionService();

  late Future<List<NotificacionModel>> _notificacionesFuture;

  @override
  void initState() {
    super.initState();

    _notificacionesFuture = _notificacionService.getNotificaciones();
  }

  Future<void> _recargarNotificaciones() async {
    final nuevoFuture = _notificacionService.getNotificaciones();

    setState(() {
      _notificacionesFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _formatearFecha(String fecha) {
    if (fecha.isEmpty) {
      return 'Fecha no disponible';
    }

    try {
      final fechaNotificacion = DateTime.parse(fecha).toLocal();

      final ahora = DateTime.now();

      final diferencia = ahora.difference(fechaNotificacion);

      if (diferencia.inSeconds < 60) {
        return 'Hace unos segundos';
      }

      if (diferencia.inMinutes < 60) {
        return diferencia.inMinutes == 1
            ? 'Hace 1 minuto'
            : 'Hace ${diferencia.inMinutes} minutos';
      }

      if (diferencia.inHours < 24) {
        return diferencia.inHours == 1
            ? 'Hace 1 hora'
            : 'Hace ${diferencia.inHours} horas';
      }

      if (diferencia.inDays < 7) {
        return diferencia.inDays == 1
            ? 'Hace 1 día'
            : 'Hace ${diferencia.inDays} días';
      }

      final dia = fechaNotificacion.day.toString().padLeft(2, '0');

      final mes = fechaNotificacion.month.toString().padLeft(2, '0');

      return '$dia/$mes/${fechaNotificacion.year}';
    } catch (_) {
      return fecha;
    }
  }

  IconData _obtenerIcono(String titulo) {
    final texto = titulo.toLowerCase();

    if (texto.contains('mensaje') || texto.contains('coment')) {
      return Icons.chat_bubble_rounded;
    }

    if (texto.contains('evento')) {
      return Icons.event_rounded;
    }

    if (texto.contains('material')) {
      return Icons.description_rounded;
    }

    if (texto.contains('gasto') || texto.contains('pago')) {
      return Icons.account_balance_wallet_rounded;
    }

    if (texto.contains('círculo') ||
        texto.contains('circulo') ||
        texto.contains('miembro')) {
      return Icons.groups_rounded;
    }

    return Icons.notifications_rounded;
  }

  Widget _construirEncabezado(BuildContext context, int cantidad) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C3DF4), Color(0xFFB63BE8), Color(0xFFE74292)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C3DF4).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 35,
            ),
          ),

          const SizedBox(width: 17),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tus notificaciones',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  cantidad == 1
                      ? 'Tienes 1 notificación'
                      : 'Tienes $cantidad notificaciones',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Actualizar',
            onPressed: _recargarNotificaciones,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjeta(
    BuildContext context,
    NotificacionModel notificacion,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: notificacion.leida
            ? colors.surfaceContainerLow
            : colors.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          if (!notificacion.leida) {
            try {
              await _notificacionService.marcarComoLeida(notificacion.id);

              await _recargarNotificaciones();
            } catch (error) {
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No se pudo marcar la notificación como leída'),
                ),
              );
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  _obtenerIcono(notificacion.titulo),
                  color: colors.onPrimaryContainer,
                  size: 27,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notificacion.titulo.isEmpty
                          ? 'Nueva notificación'
                          : notificacion.titulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      notificacion.contenido,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 11),

                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          _formatearFecha(notificacion.fecha),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Column(
                children: [
                  if (!notificacion.leida)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),

                  const SizedBox(height: 8),

                  Icon(
                    notificacion.leida
                        ? Icons.check_circle_outline_rounded
                        : Icons.chevron_right_rounded,
                    color: notificacion.leida
                        ? Colors.green
                        : colors.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirEstadoVacio(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 60,
                color: colors.onPrimaryContainer,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'No tienes notificaciones',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Aquí aparecerán los mensajes, eventos, materiales y novedades de tus círculos.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 23),

            FilledButton.icon(
              onPressed: _recargarNotificaciones,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Actualizar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirError(BuildContext context, Object error) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 75, color: colors.error),

            const SizedBox(height: 20),

            Text(
              'No se pudieron cargar las notificaciones',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _recargarNotificaciones,
              icon: const Icon(Icons.refresh_rounded),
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
      body: SafeArea(
        child: FutureBuilder<List<NotificacionModel>>(
          future: _notificacionesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _construirError(context, snapshot.error!);
            }

            final notificaciones = snapshot.data ?? [];

            return RefreshIndicator(
              onRefresh: _recargarNotificaciones,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _construirEncabezado(
                        context,
                        notificaciones.length,
                      ),
                    ),
                  ),

                  if (notificaciones.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _construirEstadoVacio(context),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 14),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            Text(
                              'Actividad reciente',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const Spacer(),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                notificaciones.length.toString(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 35),
                      sliver: SliverList.separated(
                        itemCount: notificaciones.length,
                        separatorBuilder: (_, __) {
                          return const SizedBox(height: 13);
                        },
                        itemBuilder: (context, index) {
                          return _construirTarjeta(
                            context,
                            notificaciones[index],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
