import 'package:flutter/material.dart';

import '../../../models/gasto_detalle_model.dart';
import '../../../models/gasto_model.dart';
import '../../../models/miembro_model.dart';

import '../../../services/gasto_service.dart';
import '../../../services/miembro_service.dart';

class GastosPage extends StatefulWidget {
  final int circuloId;

  const GastosPage({
    super.key,
    required this.circuloId,
  });

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  final GastoService _gastoService = const GastoService();
  final MiembroService _miembroService =
      const MiembroService();

  late Future<List<GastoModel>> _gastosFuture;

  bool _procesando = false;

  @override
  void initState() {
    super.initState();
    _gastosFuture = _gastoService.getGastos(
      widget.circuloId,
    );
  }

  Future<void> _recargar() async {
    final nuevoFuture = _gastoService.getGastos(
      widget.circuloId,
    );

    setState(() {
      _gastosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _mensajeError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('DioException: ', '');
  }

  String _moneda(double monto) {
    return 'S/ ${monto.toStringAsFixed(2)}';
  }

  Future<void> _mostrarCrearGasto() async {
    if (_procesando) return;

    try {
      final miembros = await _miembroService.getMiembros(
        widget.circuloId,
      );

      if (!mounted) return;

      final miembrosActivos = miembros.where((miembro) {
        return miembro.estado.toLowerCase() == 'activo';
      }).toList();

      if (miembrosActivos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'El círculo no tiene miembros activos',
            ),
          ),
        );

        return;
      }

      final creado = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) {
          return _CrearGastoFormulario(
            circuloId: widget.circuloId,
            miembros: miembrosActivos,
            gastoService: _gastoService,
          );
        },
      );

      if (creado == true) {
        await _recargar();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gasto registrado correctamente',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_mensajeError(e)),
        ),
      );
    }
  }

  Future<void> _eliminarGasto(
    GastoModel gasto,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar gasto'),
          content: Text(
            '¿Deseas eliminar el gasto de '
            '${_moneda(gasto.montoTotal)}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .error,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      setState(() {
        _procesando = true;
      });

      await _gastoService.eliminarGasto(gasto.id);

      if (!mounted) return;

      Navigator.pop(context);

      await _recargar();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gasto eliminado'),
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
          _procesando = false;
        });
      }
    }
  }

  Future<void> _marcarPagado({
    required GastoModel gasto,
    required GastoDetalleModel detalle,
  }) async {
    try {
      setState(() {
        _procesando = true;
      });

      await _gastoService.marcarPagado(
        gastoId: gasto.id,
        usuarioId: detalle.usuarioId,
      );

      if (!mounted) return;

      Navigator.pop(context);

      await _recargar();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${detalle.nombreCompleto} fue marcado '
            'como pagado',
          ),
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
          _procesando = false;
        });
      }
    }
  }

  void _mostrarDetalle(GastoModel gasto) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            minChildSize: 0.45,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  30,
                ),
                children: [
                  Text(
                    gasto.descripcion.isEmpty
                        ? 'Detalle del gasto'
                        : gasto.descripcion,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _moneda(gasto.montoTotal),
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Pagado por '
                    '${gasto.nombreCompletoPagador}',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _resumenPequeno(
                          context,
                          titulo: 'Pagado',
                          valor: _moneda(
                            gasto.totalPagado,
                          ),
                          icono:
                              Icons.check_circle_rounded,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _resumenPequeno(
                          context,
                          titulo: 'Pendiente',
                          valor: _moneda(
                            gasto.totalPendiente,
                          ),
                          icono:
                              Icons.schedule_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'División del gasto',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (gasto.detalles.isEmpty)
                    const Text(
                      'No se encontraron detalles del gasto.',
                    )
                  else
                    ...gasto.detalles.map((detalle) {
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        color: colors.surfaceContainer,
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              detalle.nombreCompleto
                                      .isNotEmpty
                                  ? detalle
                                      .nombreCompleto[0]
                                      .toUpperCase()
                                  : '?',
                            ),
                          ),
                          title: Text(
                            detalle.nombreCompleto,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            detalle.pagado
                                ? 'Pago realizado'
                                : 'Pago pendiente',
                          ),
                          trailing: detalle.pagado
                              ? Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .end,
                                  children: [
                                    Text(
                                      _moneda(
                                        detalle
                                            .montoAsignado,
                                      ),
                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                    Icon(
                                      Icons
                                          .check_circle_rounded,
                                      color: colors.primary,
                                      size: 19,
                                    ),
                                  ],
                                )
                              : TextButton(
                                  onPressed: _procesando
                                      ? null
                                      : () {
                                          _marcarPagado(
                                            gasto: gasto,
                                            detalle: detalle,
                                          );
                                        },
                                  child: Text(
                                    _moneda(
                                      detalle.montoAsignado,
                                    ),
                                  ),
                                ),
                        ),
                      );
                    }),

                  const SizedBox(height: 15),

                  OutlinedButton.icon(
                    onPressed: _procesando
                        ? null
                        : () {
                            _eliminarGasto(gasto);
                          },
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                    ),
                    label: Text(
                      'Eliminar gasto',
                      style: TextStyle(
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _resumenPequeno(
    BuildContext context, {
    required String titulo,
    required String valor,
    required IconData icono,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: colors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            titulo,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            valor,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezado(
    BuildContext context,
    List<GastoModel> gastos,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final total = gastos.fold<double>(
      0,
      (suma, gasto) => suma + gasto.montoTotal,
    );

    final pendiente = gastos.fold<double>(
      0,
      (suma, gasto) => suma + gasto.totalPendiente,
    );

    return Container(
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
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 30,
              ),
              SizedBox(width: 12),
              Text(
                'Resumen de gastos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _datoEncabezado(
                  titulo: 'Total',
                  valor: _moneda(total),
                ),
              ),
              Container(
                width: 1,
                height: 45,
                color: Colors.white30,
              ),
              Expanded(
                child: _datoEncabezado(
                  titulo: 'Pendiente',
                  valor: _moneda(pendiente),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datoEncabezado({
    required String titulo,
    required String valor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaGasto(
    BuildContext context,
    GastoModel gasto,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => _mostrarDetalle(gasto),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.payments_rounded,
                  color: colors.onPrimaryContainer,
                  size: 29,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      gasto.descripcion.isEmpty
                          ? 'Gasto sin descripción'
                          : gasto.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Pagó ${gasto.nombreCompletoPagador}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${gasto.cantidadPagados} pagados · '
                      '${gasto.cantidadPendientes} pendientes',
                      style:
                          theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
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
                    style:
                        theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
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
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.receipt_long_rounded,
            size: 85,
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
            'Registra un gasto y divídelo entre los '
            'miembros del círculo.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton.icon(
              onPressed: _mostrarCrearGasto,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Registrar gasto'),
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
      appBar: AppBar(
        title: const Text('Gastos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _procesando ? null : _recargar,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            _procesando ? null : _mostrarCrearGasto,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo gasto'),
      ),
      body: FutureBuilder<List<GastoModel>>(
        future: _gastosFuture,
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

          final gastos = snapshot.data ?? [];

          if (gastos.isEmpty) {
            return _estadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.separated(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                20,
                100,
              ),
              itemCount: gastos.length + 1,
              separatorBuilder: (_, __) {
                return const SizedBox(height: 12);
              },
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding:
                        const EdgeInsets.only(bottom: 12),
                    child: _encabezado(
                      context,
                      gastos,
                    ),
                  );
                }

                return _tarjetaGasto(
                  context,
                  gastos[index - 1],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CrearGastoFormulario extends StatefulWidget {
  final int circuloId;
  final List<MiembroModel> miembros;
  final GastoService gastoService;

  const _CrearGastoFormulario({
    required this.circuloId,
    required this.miembros,
    required this.gastoService,
  });

  @override
  State<_CrearGastoFormulario> createState() =>
      _CrearGastoFormularioState();
}

class _CrearGastoFormularioState
    extends State<_CrearGastoFormulario> {
  final _formKey = GlobalKey<FormState>();

  final _montoController = TextEditingController();
  final _descripcionController =
      TextEditingController();

  final Set<int> _seleccionados = {};

  bool _guardando = false;

  @override
  void initState() {
    super.initState();

    _seleccionados.addAll(
      widget.miembros.map((miembro) => miembro.id),
    );

    _montoController.addListener(_actualizar);
  }

  @override
  void dispose() {
    _montoController.removeListener(_actualizar);
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _actualizar() {
    setState(() {});
  }

  double get _monto {
    return double.tryParse(
          _montoController.text
              .trim()
              .replaceAll(',', '.'),
        ) ??
        0;
  }

  double get _montoPorPersona {
    if (_seleccionados.isEmpty) return 0;

    return _monto / _seleccionados.length;
  }

  String _mensajeError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '');
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_seleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecciona al menos un miembro',
          ),
        ),
      );

      return;
    }

    try {
      setState(() {
        _guardando = true;
      });

      await widget.gastoService.crearGasto(
        circuloId: widget.circuloId,
        montoTotal: _monto,
        descripcion: _descripcionController.text,
        miembrosIds: _seleccionados.toList(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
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
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom:
              MediaQuery.of(context).viewInsets.bottom +
                  20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Registrar gasto',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: _montoController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Monto total',
                    prefixText: 'S/ ',
                    prefixIcon:
                        Icon(Icons.payments_rounded),
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    final monto = double.tryParse(
                      valor
                              ?.trim()
                              .replaceAll(',', '.') ??
                          '',
                    );

                    if (monto == null || monto <= 0) {
                      return 'Ingresa un monto válido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: _descripcionController,
                  maxLength: 255,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    hintText:
                        'Ejemplo: Compra de alimentos',
                    prefixIcon:
                        Icon(Icons.description_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Dividir entre',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Selecciona quiénes participaron '
                  'en este gasto.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: widget.miembros.map((miembro) {
                      final seleccionado =
                          _seleccionados.contains(
                        miembro.id,
                      );

                      return CheckboxListTile(
                        value: seleccionado,
                        title: Text(miembro.nombre),
                        subtitle: Text(
                          miembro.rol.toLowerCase() ==
                                  'admin'
                              ? 'Administrador'
                              : 'Miembro',
                        ),
                        secondary: CircleAvatar(
                          child: Text(
                            miembro.nombre.isNotEmpty
                                ? miembro.nombre[0]
                                    .toUpperCase()
                                : '?',
                          ),
                        ),
                        onChanged: (valor) {
                          setState(() {
                            if (valor == true) {
                              _seleccionados.add(
                                miembro.id,
                              );
                            } else {
                              _seleccionados.remove(
                                miembro.id,
                              );
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'División estimada',
                        style:
                            theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'S/ ${_montoPorPersona.toStringAsFixed(2)} '
                        'por persona',
                        style:
                            theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_seleccionados.length} '
                        '${_seleccionados.length == 1 ? 'miembro' : 'miembros'}',
                        style:
                            theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _guardando ? null : _guardar,
                    icon: _guardando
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
                            Icons.save_rounded,
                          ),
                    label: Text(
                      _guardando
                          ? 'Guardando...'
                          : 'Registrar gasto',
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