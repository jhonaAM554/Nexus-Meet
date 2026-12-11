import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../models/gasto_model.dart';

import '../../../services/circulo_service.dart';
import '../../../services/gasto_service.dart';

import '../../circulos/pages/gastos_page.dart';

class GastosGeneralesPage extends StatefulWidget {
  const GastosGeneralesPage({super.key});

  @override
  State<GastosGeneralesPage> createState() => _GastosGeneralesPageState();
}

class _GastosGeneralesPageState extends State<GastosGeneralesPage> {
  final CirculoService _circuloService = const CirculoService();
  final GastoService _gastoService = const GastoService();

  late Future<List<_GastoGeneralItem>> _gastosFuture;

  @override
  void initState() {
    super.initState();
    _gastosFuture = _cargarGastos();
  }

  Future<List<_GastoGeneralItem>> _cargarGastos() async {
    final circulos = await _circuloService.getCirculos();

    final resultados = await Future.wait(
      circulos.map((circulo) async {
        try {
          final gastos = await _gastoService.getGastos(circulo.id);

          return gastos.map((gasto) {
            return _GastoGeneralItem(
              gasto: gasto,
              circulo: circulo,
            );
          }).toList();
        } catch (_) {
          return <_GastoGeneralItem>[];
        }
      }),
    );

    final gastos = resultados.expand((lista) => lista).toList();

    gastos.sort(
      (a, b) => b.gasto.id.compareTo(a.gasto.id),
    );

    return gastos;
  }

  Future<void> _recargar() async {
    final nuevoFuture = _cargarGastos();

    setState(() {
      _gastosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _moneda(double monto) {
    return 'S/ ${monto.toStringAsFixed(2)}';
  }

  String _mensajeError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _abrirGastosDelCirculo(
    _GastoGeneralItem item,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GastosPage(
          circuloId: item.circulo.id,
        ),
      ),
    );

    await _recargar();
  }

  Widget _encabezado(
    BuildContext context,
    List<_GastoGeneralItem> items,
  ) {
    final theme = Theme.of(context);

    final total = items.fold<double>(
      0,
      (suma, item) => suma + item.gasto.montoTotal,
    );

    final pendiente = items.fold<double>(
      0,
      (suma, item) => suma + item.gasto.totalPendiente,
    );

    final pagado = items.fold<double>(
      0,
      (suma, item) => suma + item.gasto.totalPagado,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 32,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Resumen general',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            _moneda(total),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Total registrado',
            style: TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _datoResumen(
                  titulo: 'Pagado',
                  valor: _moneda(pagado),
                  icono: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _datoResumen(
                  titulo: 'Pendiente',
                  valor: _moneda(pendiente),
                  icono: Icons.schedule_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datoResumen({
    required String titulo,
    required String valor,
    required IconData icono,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaGasto(
    BuildContext context,
    _GastoGeneralItem item,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final gasto = item.gasto;
    final circulo = item.circulo;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          _abrirGastosDelCirculo(item);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 57,
                height: 57,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: colors.onPrimaryContainer,
                  size: 29,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gasto.descripcion.trim().isEmpty
                          ? 'Gasto sin descripción'
                          : gasto.descripcion,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 17,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            circulo.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Pagó ${gasto.nombreCompletoPagador}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${gasto.cantidadPagados} pagados · '
                      '${gasto.cantidadPendientes} pendientes',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: gasto.cantidadPendientes > 0
                            ? colors.error
                            : colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _moneda(gasto.montoTotal),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: colors.onSurfaceVariant,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _recargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 90,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'No hay gastos registrados',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Los gastos creados dentro de tus círculos aparecerán aquí.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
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
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 80,
              color: colors.error,
            ),
            const SizedBox(height: 18),
            Text(
              'No se pudieron cargar los gastos',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _mensajeError(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FutureBuilder<List<_GastoGeneralItem>>(
        future: _gastosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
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

          final gastos = snapshot.data ?? [];

          if (gastos.isEmpty) {
            return _estadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                35,
              ),
              itemCount: gastos.length + 2,
              separatorBuilder: (_, __) {
                return const SizedBox(height: 13);
              },
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _encabezado(context, gastos);
                }

                if (index == 1) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      top: 12,
                      bottom: 2,
                    ),
                    child: Text(
                      'Todos los gastos',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                return _tarjetaGasto(
                  context,
                  gastos[index - 2],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _GastoGeneralItem {
  final GastoModel gasto;
  final CirculoModel circulo;

  const _GastoGeneralItem({
    required this.gasto,
    required this.circulo,
  });
}