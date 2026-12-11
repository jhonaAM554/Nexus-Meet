import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/circulo_model.dart';
import '../../../services/circulo_detail_service.dart';

import '../../chat/pages/chat_page.dart';
import 'eventos_page.dart';
import 'materiales_page.dart';
import 'miembros_page.dart';
import 'gastos_page.dart';

class CirculoDetailPage extends StatefulWidget {
  final int circuloId;

  const CirculoDetailPage({super.key, required this.circuloId});

  @override
  State<CirculoDetailPage> createState() => _CirculoDetailPageState();
}

class _CirculoDetailPageState extends State<CirculoDetailPage> {
  final CirculoDetailService _service = const CirculoDetailService();

  late Future<CirculoModel> _circuloFuture;

  bool _saliendo = false;

  @override
  void initState() {
    super.initState();

    _circuloFuture = _service.getCirculo(widget.circuloId);
  }

  Future<void> _recargar() async {
    final nuevoFuture = _service.getCirculo(widget.circuloId);

    setState(() {
      _circuloFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  String _mensajeError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _copiarCodigo(String? codigo) async {
    if (codigo == null || codigo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El código no está disponible')),
      );

      return;
    }

    await Clipboard.setData(ClipboardData(text: codigo));

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Código copiado')));
  }

  Future<void> _salirDelCirculo(CirculoModel circulo) async {
    if (_saliendo) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          icon: Icon(Icons.logout_rounded, color: colors.error),
          title: const Text('Salir del círculo'),
          content: Text(
            'Dejarás de acceder al chat, materiales y eventos de "${circulo.nombre}".',
            textAlign: TextAlign.center,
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
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    setState(() {
      _saliendo = true;
    });

    try {
      await _service.salirCirculo(circulo.id);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_mensajeError(e))));
    } finally {
      if (mounted) {
        setState(() {
          _saliendo = false;
        });
      }
    }
  }

  void _abrirPagina(Widget pagina) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pagina));
  }

  Widget _etiqueta(
    BuildContext context, {
    required IconData icono,
    required String texto,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            texto,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezadoCirculo(BuildContext context, CirculoModel circulo) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final miembros = circulo.miembros;

    final capacidad = circulo.maxMiembros;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primaryContainer, colors.secondaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.groups_rounded,
                    color: colors.onPrimary,
                    size: 33,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        circulo.nombre,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        circulo.curso ?? 'Curso no especificado',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onPrimaryContainer.withValues(
                            alpha: 0.78,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              circulo.descripcion?.trim().isNotEmpty == true
                  ? circulo.descripcion!
                  : 'Este círculo no tiene una descripción.',
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.45,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                _etiqueta(
                  context,
                  icono: Icons.people_alt_rounded,
                  texto: '$miembros ${miembros == 1 ? 'miembro' : 'miembros'}',
                ),
                _etiqueta(
                  context,
                  icono: Icons.groups_2_rounded,
                  texto: capacidad == null
                      ? 'Sin límite'
                      : '$miembros de $capacidad integrantes',
                ),
                if (circulo.tipo != null && circulo.tipo!.trim().isNotEmpty)
                  _etiqueta(
                    context,
                    icono: Icons.category_rounded,
                    texto: circulo.tipo!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _codigoInvitacion(BuildContext context, CirculoModel circulo) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final codigo = circulo.codigoInvitacion ?? 'No disponible';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(Icons.key_rounded, color: colors.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Código de invitación',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  codigo,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.2,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Copiar código',
            onPressed: () {
              _copiarCodigo(circulo.codigoInvitacion);
            },
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaSeccion(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(21),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icono, color: colors.onPrimaryContainer, size: 28),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descripcion,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoError(BuildContext context, Object error) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_3_outlined, size: 80, color: colors.error),
            const SizedBox(height: 18),
            Text(
              'No se pudo cargar el círculo',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              _mensajeError(error),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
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
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        title: Text(
          'Detalle del círculo',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _saliendo ? null : _recargar,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<CirculoModel>(
        future: _circuloFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _estadoError(context, snapshot.error!);
          }

          if (!snapshot.hasData) {
            return _estadoError(
              context,
              Exception('No se encontró la información del círculo'),
            );
          }

          final circulo = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 34),
              children: [
                _encabezadoCirculo(context, circulo),
                const SizedBox(height: 14),
                _codigoInvitacion(context, circulo),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Text(
                      'Secciones',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '5 opciones',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _tarjetaSeccion(
                  context,
                  icono: Icons.people_alt_outlined,
                  titulo: 'Miembros',
                  descripcion: 'Consulta los integrantes y administradores.',
                  onTap: () {
                    _abrirPagina(MiembrosPage(circuloId: circulo.id));
                  },
                ),
                const SizedBox(height: 12),
                _tarjetaSeccion(
                  context,
                  icono: Icons.forum_outlined,
                  titulo: 'Chat',
                  descripcion: 'Conversa y comparte archivos con el grupo.',
                  onTap: () {
                    _abrirPagina(ChatPage(circuloId: circulo.id));
                  },
                ),
                const SizedBox(height: 12),
                _tarjetaSeccion(
                  context,
                  icono: Icons.calendar_month_outlined,
                  titulo: 'Eventos',
                  descripcion: 'Revisa exámenes, reuniones y actividades.',
                  onTap: () {
                    _abrirPagina(EventosPage(circuloId: circulo.id));
                  },
                ),
                const SizedBox(height: 12),
                _tarjetaSeccion(
                  context,
                  icono: Icons.folder_copy_outlined,
                  titulo: 'Materiales',
                  descripcion: 'Accede a documentos y recursos compartidos.',
                  onTap: () {
                    _abrirPagina(MaterialesPage(circuloId: circulo.id));
                  },
                ),
                const SizedBox(height: 12),

                _tarjetaSeccion(
                  context,
                  icono: Icons.account_balance_wallet_outlined,
                  titulo: 'Gastos',
                  descripcion:
                      'Registra gastos y controla los pagos del grupo.',
                  onTap: () {
                    _abrirPagina(GastosPage(circuloId: circulo.id));
                  },
                ),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.error,
                    side: BorderSide(
                      color: colors.error.withValues(alpha: 0.7),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _saliendo
                      ? null
                      : () {
                          _salirDelCirculo(circulo);
                        },
                  icon: _saliendo
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.logout_rounded),
                  label: Text(
                    _saliendo ? 'Saliendo...' : 'Salir del círculo',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
