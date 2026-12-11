import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../services/circulo_service.dart';

import '../widgets/explore_circle_card.dart';

class ExplorarPage extends StatefulWidget {
  const ExplorarPage({super.key});

  @override
  State<ExplorarPage> createState() => _ExplorarPageState();
}

class _ExplorarPageState extends State<ExplorarPage> {
  final CirculoService _circuloService = const CirculoService();

  final TextEditingController _searchController = TextEditingController();

  late Future<List<CirculoModel>> _circulosFuture;

  Timer? _temporizadorBusqueda;

  String _textoBusqueda = '';

  @override
  void initState() {
    super.initState();

    _circulosFuture = _circuloService.getCirculos();
  }

  @override
  void dispose() {
    _temporizadorBusqueda?.cancel();
    _searchController.dispose();

    super.dispose();
  }

  Future<void> _recargar() async {
    final nuevoFuture = _textoBusqueda.trim().isEmpty
        ? _circuloService.getCirculos()
        : _circuloService.buscarCirculos(
            texto: _textoBusqueda.trim(),
          );

    setState(() {
      _circulosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  void _buscarMientrasEscribe(String texto) {
    _temporizadorBusqueda?.cancel();

    _temporizadorBusqueda = Timer(
      const Duration(milliseconds: 500),
      () {
        if (!mounted) return;

        _realizarBusqueda(texto);
      },
    );
  }

  void _realizarBusqueda(String texto) {
    final busqueda = texto.trim();

    setState(() {
      _textoBusqueda = busqueda;

      _circulosFuture = busqueda.isEmpty
          ? _circuloService.getCirculos()
          : _circuloService.buscarCirculos(
              texto: busqueda,
            );
    });
  }

  void _limpiarBusqueda() {
    _temporizadorBusqueda?.cancel();

    _searchController.clear();
    _realizarBusqueda('');
  }

  String _mensajeError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Widget _construirEncabezado(
    BuildContext context, {
    required int? cantidad,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Descubre círculos',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          'Encuentra comunidades, grupos de estudio y actividades universitarias.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
        ),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF6C3DF4),
                Color(0xFFD93C98),
                Color(0xFFFF7A3D),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF6C3DF4,
                ).withValues(alpha: 0.22),
                blurRadius: 22,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cantidad == null
                          ? 'Buscando círculos...'
                          : cantidad == 1
                          ? '1 círculo disponible'
                          : '$cantidad círculos disponibles',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Únete y conecta con otros estudiantes.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Actualizar',
                onPressed: _recargar,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirBuscador(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _buscarMientrasEscribe,
      onSubmitted: _realizarBusqueda,
      decoration: InputDecoration(
        hintText: 'Buscar por nombre o curso...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                onPressed: _limpiarBusqueda,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: colors.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(
            color: colors.primary,
            width: 1.7,
          ),
        ),
      ),
    );
  }

  Widget _construirTituloResultados(
    BuildContext context,
    int cantidad,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Text(
          _textoBusqueda.isEmpty
              ? 'Círculos disponibles'
              : 'Resultados de búsqueda',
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
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            cantidad.toString(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirCargando(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) {
        return Container(
          height: 135,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _construirEstadoVacio(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final buscando = _textoBusqueda.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 45,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                buscando
                    ? Icons.search_off_rounded
                    : Icons.groups_3_outlined,
                size: 54,
                color: colors.onPrimaryContainer,
              ),
            ),

            const SizedBox(height: 22),

            Text(
              buscando
                  ? 'No encontramos resultados'
                  : 'No hay círculos disponibles',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              buscando
                  ? 'Prueba escribiendo otro nombre, curso o palabra clave.'
                  : 'Cuando existan nuevos círculos aparecerán en esta sección.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),

            const SizedBox(height: 23),

            if (buscando)
              FilledButton.icon(
                onPressed: _limpiarBusqueda,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Limpiar búsqueda'),
              )
            else
              FilledButton.icon(
                onPressed: _recargar,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Actualizar'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _construirError(
    BuildContext context,
    Object error,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 45,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 70,
                color: colors.error,
              ),

              const SizedBox(height: 18),

              Text(
                'No se pudieron cargar los círculos',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                _mensajeError(error),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),

              const SizedBox(height: 23),

              FilledButton.icon(
                onPressed: _recargar,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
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
        child: FutureBuilder<List<CirculoModel>>(
          future: _circulosFuture,
          builder: (context, snapshot) {
            final circulos = snapshot.data ?? [];

            return RefreshIndicator(
              onRefresh: _recargar,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _construirEncabezado(
                        context,
                        cantidad:
                            snapshot.connectionState ==
                                ConnectionState.waiting
                            ? null
                            : circulos.length,
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      22,
                      20,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _construirBuscador(context),
                    ),
                  ),

                  if (snapshot.connectionState ==
                      ConnectionState.waiting)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        22,
                        20,
                        35,
                      ),
                      sliver: SliverFillRemaining(
                        hasScrollBody: false,
                        child: _construirCargando(context),
                      ),
                    )
                  else if (snapshot.hasError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _construirError(
                        context,
                        snapshot.error!,
                      ),
                    )
                  else if (circulos.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _construirEstadoVacio(context),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        24,
                        20,
                        14,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _construirTituloResultados(
                          context,
                          circulos.length,
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        35,
                      ),
                      sliver: SliverList.separated(
                        itemCount: circulos.length,
                        separatorBuilder: (_, __) {
                          return const SizedBox(height: 14);
                        },
                        itemBuilder: (context, index) {
                          final circulo = circulos[index];

                          return ExploreCircleCard(
                            circulo: circulo,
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