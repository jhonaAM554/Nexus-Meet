import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../../services/circulo_service.dart';

import '../../home/widgets/circle_card.dart';
import 'circulo_detail_page.dart';
import 'crear_circulo_page.dart';

class CirculosPage extends StatefulWidget {
  const CirculosPage({super.key});

  @override
  State<CirculosPage> createState() => _CirculosPageState();
}

class _CirculosPageState extends State<CirculosPage> {
  final CirculoService service = const CirculoService();

  late Future<List<CirculoModel>> circulosFuture;

  final TextEditingController buscadorController = TextEditingController();

  String textoBusqueda = '';

  String filtroTipo = 'Todos';

  @override
  void initState() {
    super.initState();

    circulosFuture = service.getCirculos();
  }

  @override
  void dispose() {
    buscadorController.dispose();
    super.dispose();
  }

  Future<void> recargar() async {
    final nuevoFuture = service.getCirculos();

    setState(() {
      circulosFuture = nuevoFuture;
    });

    await nuevoFuture;
  }

  Future<void> abrirCirculo(CirculoModel circulo) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CirculoDetailPage(circuloId: circulo.id),
      ),
    );

    if (resultado == true) {
      await recargar();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saliste del círculo correctamente')),
      );
    }
  }

  void buscarCirculo(String texto) {
    setState(() {
      textoBusqueda = texto.toLowerCase();
    });
  }

  void cambiarFiltro(String tipo) {
    setState(() {
      filtroTipo = tipo;
    });
  }

  Future<void> abrirCrearCirculo() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CrearCirculoPage()),
    );

    if (resultado == true) {
      await recargar();
    }
  }

  Future<void> mostrarDialogoUnirse() async {
    final codigoController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool cargando = false;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> unirse() async {
              if (cargando) return;

              if (!(formKey.currentState?.validate() ?? false)) {
                return;
              }

              setDialogState(() {
                cargando = true;
              });

              try {
                await service.unirseCirculo(codigoController.text.trim());

                if (!dialogContext.mounted) return;

                Navigator.of(dialogContext).pop();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Te uniste al círculo correctamente'),
                  ),
                );

                await recargar();
              } catch (e) {
                if (!dialogContext.mounted) return;

                setDialogState(() {
                  cargando = false;
                });

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                  ),
                );
              }
            }

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.group_add_rounded),
                  SizedBox(width: 10),
                  Expanded(child: Text('Unirme a un círculo')),
                ],
              ),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: codigoController,
                  enabled: !cargando,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Código de invitación',
                    hintText: 'Ejemplo: ABC123',
                    prefixIcon: Icon(Icons.key_rounded),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa el código de invitación';
                    }

                    return null;
                  },
                  onFieldSubmitted: (_) {
                    unirse();
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: cargando
                      ? null
                      : () {
                          Navigator.of(dialogContext).pop();
                        },
                  child: const Text('Cancelar'),
                ),
                FilledButton.icon(
                  onPressed: cargando ? null : unirse,
                  icon: cargando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login_rounded),
                  label: Text(cargando ? 'Uniéndome...' : 'Unirme'),
                ),
              ],
            );
          },
        );
      },
    );

    // No coloques codigoController.dispose() aquí.
  }

  void _mostrarOpciones() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.add)),
                  title: const Text('Crear círculo'),
                  subtitle: const Text('Crear una nueva comunidad'),
                  onTap: () {
                    Navigator.pop(context);
                    abrirCrearCirculo();
                  },
                ),

                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.group_add)),
                  title: const Text('Unirme con código'),
                  subtitle: const Text('Ingresar código de invitación'),
                  onTap: () {
                    Navigator.pop(context);
                    mostrarDialogoUnirse();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarOpciones,
        icon: const Icon(Icons.add),
        label: const Text("Nuevo"),
      ),

      body: SafeArea(
        child: FutureBuilder<List<CirculoModel>>(
          future: circulosFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              List<CirculoModel> lista = snapshot.data!;

              if (textoBusqueda.isNotEmpty) {
                lista = lista.where((circulo) {
                  return circulo.nombre.toLowerCase().contains(textoBusqueda) ||
                      (circulo.curso ?? "").toLowerCase().contains(
                        textoBusqueda,
                      );
                }).toList();
              }

              if (filtroTipo != "Todos") {
                lista = lista.where((circulo) {
                  return (circulo.tipo ?? "").toLowerCase() ==
                      filtroTipo.toLowerCase();
                }).toList();
              }

              snapshot = AsyncSnapshot.withData(ConnectionState.done, lista);
            }

            return RefreshIndicator(
              onRefresh: recargar,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _construirEncabezado(
                      context,
                      cantidad: snapshot.data?.length,
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: TextField(
                        controller: buscadorController,
                        onChanged: buscarCirculo,
                        decoration: InputDecoration(
                          hintText: "Buscar un círculo...",
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 10,
                        children: [
                          ChoiceChip(
                            label: const Text("Todos"),
                            selected: filtroTipo == "Todos",
                            onSelected: (_) => cambiarFiltro("Todos"),
                          ),

                          ChoiceChip(
                            label: const Text("Estudio"),
                            selected: filtroTipo == "estudio",
                            onSelected: (_) => cambiarFiltro("estudio"),
                          ),

                          ChoiceChip(
                            label: const Text("Comida"),
                            selected: filtroTipo == "comida",
                            onSelected: (_) => cambiarFiltro("comida"),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (snapshot.hasError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _construirError(context, snapshot.error),
                    )
                  else if ((snapshot.data ?? []).isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _construirEstadoVacio(context),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      sliver: SliverList.separated(
                        itemCount: snapshot.data!.length,

                        separatorBuilder: (_, __) => const SizedBox(height: 14),

                        itemBuilder: (context, index) {
                          final circulo = snapshot.data![index];

                          return CircleCard(
                            circuloId: circulo.id,
                            name: circulo.nombre,
                            course: circulo.curso ?? "",
                            members: circulo.miembros,
                            onTap: () => abrirCirculo(circulo),
                          );
                        },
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

  Widget _construirEncabezado(BuildContext context, {int? cantidad}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Círculos",
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "Explora comunidades universitarias, crea nuevos grupos o únete mediante un código de invitación.",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xff6C3DF4),
                  Color(0xffD93C98),
                  Color(0xffFF7A3D),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withValues(alpha: .25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),

                    const Spacer(),

                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: .18),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: recargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Actualizar"),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                Text(
                  cantidad == null ? "Cargando..." : "$cantidad comunidades",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Descubre grupos de estudio, proyectos y actividades.",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: .90),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.school, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text(
                            "Estudio",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.restaurant, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text("Comida", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirError(BuildContext context, Object? error) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 0,
          color: colors.errorContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded, size: 70, color: colors.error),

                const SizedBox(height: 18),

                Text(
                  "No se pudieron cargar los círculos",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Revisa tu conexión a Internet e inténtalo nuevamente.",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 25),

                FilledButton.icon(
                  onPressed: recargar,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Reintentar"),
                ),
              ],
            ),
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
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 0,
          color: colors.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.groups_rounded,
                    color: colors.onPrimaryContainer,
                    size: 50,
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  "No hay comunidades",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Todavía no existen círculos disponibles.\nPuedes crear uno nuevo con el botón '+'",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 25),

                FilledButton.icon(
                  onPressed: _mostrarOpciones,
                  icon: const Icon(Icons.add),
                  label: const Text("Crear círculo"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
