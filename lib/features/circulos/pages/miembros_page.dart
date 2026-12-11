import 'package:flutter/material.dart';

import '../../../models/miembro_model.dart';
import '../../../services/miembro_service.dart';

class MiembrosPage extends StatefulWidget {
  final int circuloId;

  const MiembrosPage({
    super.key,
    required this.circuloId,
  });

  @override
  State<MiembrosPage> createState() => _MiembrosPageState();
}

class _MiembrosPageState extends State<MiembrosPage> {
  final MiembroService service = const MiembroService();

  late Future<List<MiembroModel>> miembrosFuture;

  @override
  void initState() {
    super.initState();
    miembrosFuture = service.getMiembros(widget.circuloId);
  }

  Future<void> recargar() async {
    final nuevoFuture = service.getMiembros(widget.circuloId);

    setState(() {
      miembrosFuture = nuevoFuture;
    });

    await nuevoFuture;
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
          'Miembros',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: recargar,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<MiembroModel>>(
        future: miembrosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _construirError(
              context,
              snapshot.error,
            );
          }

          final miembros = snapshot.data ?? [];

          if (miembros.isEmpty) {
            return _construirEstadoVacio(context);
          }

          return RefreshIndicator(
            onRefresh: recargar,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                16,
                20,
                30,
              ),
              itemCount: miembros.length + 1,
              separatorBuilder: (_, __) {
                return const SizedBox(height: 12);
              },
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          color: colors.onPrimaryContainer,
                          size: 32,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${miembros.length} miembros',
                                style:
                                    theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Integrantes actuales del círculo',
                                style:
                                    theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final miembro = miembros[index - 1];

                return _tarjetaMiembro(
                  context,
                  miembro,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _tarjetaMiembro(
    BuildContext context,
    MiembroModel miembro,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final nombre = miembro.nombre.trim().isEmpty
        ? 'Usuario'
        : miembro.nombre.trim();

    final inicial = nombre.substring(0, 1).toUpperCase();

    final esAdministrador =
        miembro.rol.toLowerCase().contains('admin') ||
        miembro.rol.toLowerCase().contains('creador');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: colors.primaryContainer,
          child: Text(
            inicial,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          nombre,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            miembro.rol,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        trailing: esAdministrador
            ? Chip(
                avatar: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 17,
                ),
                label: const Text('Admin'),
              )
            : Icon(
                Icons.person_outline_rounded,
                color: colors.onSurfaceVariant,
              ),
      ),
    );
  }

  Widget _construirError(
    BuildContext context,
    Object? error,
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
              Icons.people_alt_outlined,
              size: 70,
              color: colors.error,
            ),
            const SizedBox(height: 18),
            Text(
              'No se pudieron cargar los miembros',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error
                  .toString()
                  .replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: recargar,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoVacio(
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: recargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.group_off_outlined,
            size: 80,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'No hay miembros todavía',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Cuando otras personas se unan al círculo aparecerán aquí.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}