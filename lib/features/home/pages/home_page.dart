import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../models/evento_model.dart';
import '../../../models/notificacion_model.dart';
import '../../../models/usuario_model.dart';

import '../../../services/circulo_service.dart';
import '../../../services/evento_service.dart';
import '../../../services/notificacion_service.dart';
import '../../../services/usuario_service.dart';

import '../../circulos/pages/circulos_page.dart';
import '../../circulos/pages/circulo_detail_page.dart';

import '../widgets/event_card.dart';

import '../../eventos/pages/eventos_generales_page.dart';
import '../../materiales/pages/materiales_generales_page.dart';
import '../../gastos/pages/gastos_generales_page.dart';

import 'package:provider/provider.dart';

import '../../../core/language/language_provider.dart';


class _EventoInicio {
  final EventoModel evento;
  final int circuloId;

  const _EventoInicio({required this.evento, required this.circuloId});
}

class _DatosInicio {
  final UsuarioModel usuario;
  final List<CirculoModel> circulos;
  final List<_EventoInicio> eventos;
  final List<NotificacionModel> notificaciones;

  const _DatosInicio({
    required this.usuario,
    required this.circulos,
    required this.eventos,
    required this.notificaciones,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CirculoService _circuloService = const CirculoService();
  final EventoService _eventoService = const EventoService();
  final UsuarioService _usuarioService = const UsuarioService();

  final NotificacionService _notificacionService = const NotificacionService();

  Future<_DatosInicio>? _datosFuture;

  @override
  void initState() {
    super.initState();

    _datosFuture = _cargarDatos();
  }

  Future<_DatosInicio> _cargarDatos() async {
    final resultados = await Future.wait([
      _usuarioService.getUsuarioActual(),
      _circuloService.getCirculos(),
      _notificacionService.getNotificaciones(),
    ]);

    final usuario = resultados[0] as UsuarioModel;
    final circulos = resultados[1] as List<CirculoModel>;

    final notificaciones = resultados[2] as List<NotificacionModel>;

    final eventos = await _obtenerEventos(circulos);

    return _DatosInicio(
      usuario: usuario,
      circulos: circulos,
      eventos: eventos,
      notificaciones: notificaciones,
    );
  }

  Future<void> _abrirDetalleCirculo(int circuloId) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CirculoDetailPage(circuloId: circuloId),
      ),
    );

    if (!mounted) return;

    if (resultado == true) {
      await _recargar();
    }
  }

  Future<List<_EventoInicio>> _obtenerEventos(
    List<CirculoModel> circulos,
  ) async {
    final List<_EventoInicio> resultado = [];

    for (final circulo in circulos) {
      try {
        final eventos = await _eventoService.getEventos(circulo.id);

        for (final evento in eventos) {
          final fechaHora = evento.fechaHora;

          if (fechaHora == null) {
            continue;
          }

          if (fechaHora.isBefore(DateTime.now())) {
            continue;
          }

          resultado.add(_EventoInicio(evento: evento, circuloId: circulo.id));
        }
      } catch (error) {
        debugPrint(
          'Error obteniendo eventos del círculo '
          '${circulo.id}: $error',
        );
      }
    }

    resultado.sort((a, b) {
      final fechaA = a.evento.fechaHora;
      final fechaB = b.evento.fechaHora;

      if (fechaA == null && fechaB == null) {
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
    final nuevoFuture = _cargarDatos();

    setState(() {
      _datosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  void _abrirCirculos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CirculosPage()),
    );
  }

  void _mostrarAcceso(String modulo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selecciona un círculo para ingresar a $modulo.'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(label: 'Ir', onPressed: _abrirCirculos),
      ),
    );
  }

  String _formatearFecha(String fecha) {
    if (fecha.isEmpty) {
      return 'Fecha no disponible';
    }

    try {
      final fechaNotificacion = DateTime.parse(fecha).toLocal();

      final diferencia = DateTime.now().difference(fechaNotificacion);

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

  IconData _iconoNotificacion(String tipo) {
    final valor = tipo.toLowerCase();

    if (valor.contains('miembro') ||
        valor.contains('circulo') ||
        valor.contains('círculo')) {
      return Icons.groups_rounded;
    }

    if (valor.contains('evento')) {
      return Icons.event_rounded;
    }

    if (valor.contains('material')) {
      return Icons.description_rounded;
    }

    if (valor.contains('mensaje')) {
      return Icons.chat_bubble_rounded;
    }

    if (valor.contains('gasto') || valor.contains('pago')) {
      return Icons.account_balance_wallet_rounded;
    }

    return Icons.notifications_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: FutureBuilder<_DatosInicio>(
          future: _datosFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.none ||
                snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _construirError(context, snapshot.error!);
            }

            if (!snapshot.hasData) {
              return _construirError(
                context,
                'No se recibieron datos del servidor',
              );
            }

            final datos = snapshot.data!;

            return RefreshIndicator(
              onRefresh: _recargar,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _construirCabecera(context, datos),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _tituloSeccion(
                        context,
                        titulo: 'Mis círculos',
                        accion: 'Ver todos',
                        onPressed: _abrirCirculos,
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: datos.circulos.isEmpty
                          ? _estadoVacio(
                              context,
                              icono: Icons.groups_3_outlined,
                              titulo: 'Aún no tienes círculos',
                              descripcion:
                                  'Únete o crea un círculo para comenzar.',
                            )
                          : Column(
                              children: datos.circulos
                                  .take(2)
                                  .map(
                                    (circulo) =>
                                        _tarjetaCirculo(context, circulo),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _tituloSeccion(context, titulo: 'Próximo evento'),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: datos.eventos.isEmpty
                          ? _estadoVacio(
                              context,
                              icono: Icons.event_available_outlined,
                              titulo: 'No hay eventos próximos',
                              descripcion:
                                  'Los próximos eventos aparecerán aquí.',
                            )
                          : EventCard(
                              eventoId: datos.eventos.first.evento.id,
                              circuloId: datos.eventos.first.circuloId,
                              title: datos.eventos.first.evento.titulo,
                              date: datos.eventos.first.evento.fecha,
                              time: datos.eventos.first.evento.hora,
                              type: datos.eventos.first.evento.tipo,
                            ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _tituloSeccion(
                        context,
                        titulo: 'Actividad reciente',
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: datos.notificaciones.isEmpty
                          ? _estadoVacio(
                              context,
                              icono: Icons.notifications_none_rounded,
                              titulo: 'No hay actividad reciente',
                              descripcion:
                                  'Las novedades de tus círculos aparecerán aquí.',
                            )
                          : Column(
                              children: datos.notificaciones
                                  .take(3)
                                  .map(
                                    (notificacion) => _tarjetaActividad(
                                      context,
                                      notificacion,
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _tituloSeccion(context, titulo: 'Accesos rápidos'),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                    sliver: SliverToBoxAdapter(
                      child: _construirAccesosRapidos(context),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _construirCabecera(BuildContext context, _DatosInicio datos) {
    final theme = Theme.of(context);

    final pendientes = datos.notificaciones
        .where((notificacion) => !notificacion.leida)
        .length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6739F4), Color(0xFFA63CDF), Color(0xFFE14291)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6739F4).withValues(alpha: 0.25),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, ${datos.usuario.nombre}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'Continúa aprendiendo y conectando.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: _estadistica(
                  icono: Icons.groups_rounded,
                  cantidad: datos.circulos.length,
                  titulo: 'Círculos',
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _estadistica(
                  icono: Icons.event_rounded,
                  cantidad: datos.eventos.length,
                  titulo: 'Eventos',
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _estadistica(
                  icono: Icons.notifications_rounded,
                  cantidad: pendientes,
                  titulo: 'Avisos',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _estadistica({
    required IconData icono,
    required int cantidad,
    required String titulo,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icono, color: Colors.white, size: 23),

          const SizedBox(height: 7),

          Text(
            cantidad.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tituloSeccion(
    BuildContext context, {
    required String titulo,
    String? accion,
    VoidCallback? onPressed,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            titulo,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        if (accion != null)
          TextButton(
            onPressed: onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(accion),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward_rounded, size: 17),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tarjetaCirculo(BuildContext context, CirculoModel circulo) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: InkWell(
        onTap: () {
          _abrirDetalleCirculo(circulo.id);
        },
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C3DF4), Color(0xFFE34394)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      circulo.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      circulo.curso?.trim().isNotEmpty == true
                          ? circulo.curso!
                          : 'Curso no registrado',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 16,
                          color: colors.primary,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          '${circulo.miembros} miembros',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: colors.onPrimaryContainer,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaActividad(
    BuildContext context,
    NotificacionModel notificacion,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notificacion.leida
            ? colors.surfaceContainerLow
            : colors.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              _iconoNotificacion(notificacion.tipo),
              color: colors.onPrimaryContainer,
              size: 23,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notificacion.titulo.isEmpty
                      ? 'Nueva actividad'
                      : notificacion.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  notificacion.contenido,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  _formatearFecha(notificacion.fecha),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          if (!notificacion.leida)
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  Widget _construirAccesosRapidos(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _accesoRapido(
            context,
            icono: Icons.groups_rounded,
            titulo: 'Círculos',
            onTap: _abrirCirculos,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _accesoRapido(
            context,
            icono: Icons.event_rounded,
            titulo: 'Eventos',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EventosGeneralesPage()),
              );
            },
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _accesoRapido(
            context,
            icono: Icons.description_rounded,
            titulo: 'Material',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MaterialesGeneralesPage(),
                ),
              );
            },
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _accesoRapido(
            context,
            icono: Icons.account_balance_wallet_rounded,
            titulo: 'Gastos',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GastosGeneralesPage()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _accesoRapido(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icono, color: colors.onPrimaryContainer, size: 22),
              ),

              const SizedBox(height: 9),

              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoVacio(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String descripcion,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        children: [
          Icon(icono, size: 45, color: colors.primary),

          const SizedBox(height: 12),

          Text(
            titulo,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            descripcion,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirError(BuildContext context, Object error) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 75, color: colors.error),

            const SizedBox(height: 20),

            Text(
              'No se pudo cargar el inicio',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              error.toString().replaceFirst('Exception: ', ''),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _recargar,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
