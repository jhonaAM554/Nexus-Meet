import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';

class ComunidadPage extends StatefulWidget {
  const ComunidadPage({super.key});

  @override
  State<ComunidadPage> createState() => _ComunidadPageState();
}

class _ComunidadPageState extends State<ComunidadPage> {
  final ApiClient _api = const ApiClient();
  late Future<_FeedData> _feed;
  int _filtro = 0;

  @override
  void initState() {
    super.initState();
    _feed = _cargar();
  }

  Future<_FeedData> _cargar() async {
    final results = await Future.wait([
      _api.get('/publicaciones'),
      _api.get('/oportunidades'),
    ]);
    return _FeedData(
      _extraerLista(results[0]),
      _extraerLista(results[1]),
    );
  }

  List<Map<String, dynamic>> _extraerLista(dynamic response) {
    if (response is! Map || response['data'] is! List) return [];
    return (response['data'] as List)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _recargar() async {
    final future = _cargar();
    setState(() => _feed = future);
    await future;
  }

  Future<void> _crearOportunidad() async {
    final titulo = TextEditingController();
    final contenido = TextEditingController();
    final perfil = TextEditingController();
    final habilidades = TextEditingController();
    final cantidad = TextEditingController(text: '1');
    String modalidad = 'virtual';
    bool enviando = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Publicar oportunidad'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titulo, decoration: const InputDecoration(labelText: 'Título del proyecto')),
                const SizedBox(height: 10),
                TextField(controller: contenido, maxLines: 3, decoration: const InputDecoration(labelText: 'Describe lo que buscas')),
                const SizedBox(height: 10),
                TextField(controller: perfil, decoration: const InputDecoration(labelText: 'Perfil requerido (ej. Programador Flutter)')),
                const SizedBox(height: 10),
                TextField(controller: habilidades, decoration: const InputDecoration(labelText: 'Habilidades (separadas por comas)')),
                const SizedBox(height: 10),
                TextField(controller: cantidad, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cantidad de vacantes')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: modalidad,
                  decoration: const InputDecoration(labelText: 'Modalidad'),
                  items: const [
                    DropdownMenuItem(value: 'virtual', child: Text('Virtual')),
                    DropdownMenuItem(value: 'presencial', child: Text('Presencial')),
                    DropdownMenuItem(value: 'hibrida', child: Text('Híbrida')),
                  ],
                  onChanged: (value) => setDialogState(() => modalidad = value ?? 'virtual'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: enviando ? null : () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
            FilledButton(
              onPressed: enviando ? null : () async {
                final vacantes = int.tryParse(cantidad.text.trim());
                if (titulo.text.trim().isEmpty || contenido.text.trim().isEmpty || perfil.text.trim().isEmpty || vacantes == null || vacantes < 1) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completa los campos obligatorios.')));
                  return;
                }
                setDialogState(() => enviando = true);
                try {
                  await _api.post('/oportunidades', {
                    'titulo': titulo.text.trim(),
                    'contenido': contenido.text.trim(),
                    'modalidad': modalidad,
                    'requisitos': [
                      {
                        'perfil': perfil.text.trim(),
                        'cantidad': vacantes,
                        'habilidades': habilidades.text.trim(),
                        'descripcion': 'Vacante para ${perfil.text.trim()}',
                      }
                    ],
                  });
                  if (!mounted) return;
                  Navigator.pop(dialogContext);
                  await _recargar();
                  if (!mounted) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('¡Oportunidad publicada!')));
                } catch (e) {
                  setDialogState(() => enviando = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo publicar: $e')));
                }
              },
              child: enviando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Publicar'),
            ),
          ],
        ),
      ),
    );
    titulo.dispose();
    contenido.dispose();
    perfil.dispose();
    habilidades.dispose();
    cantidad.dispose();
  }


  Future<void> _crearPublicacion() async {
    final titulo = TextEditingController();
    final contenido = TextEditingController();
    String tipo = 'proyecto';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Crear publicación'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              value: tipo,
              decoration: const InputDecoration(labelText: 'Tipo de publicación'),
              items: const [
                DropdownMenuItem(value: 'proyecto', child: Text('Proyecto')),
                DropdownMenuItem(value: 'evento', child: Text('Evento')),
                DropdownMenuItem(value: 'concurso', child: Text('Concurso')),
              ],
              onChanged: (v) => setDialogState(() => tipo = v ?? 'proyecto'),
            ),
            const SizedBox(height: 10),
            TextField(controller: titulo, decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 10),
            TextField(controller: contenido, maxLines: 4, decoration: const InputDecoration(labelText: '¿Qué quieres compartir?')),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
            FilledButton(onPressed: () async {
              if (titulo.text.trim().isEmpty || contenido.text.trim().isEmpty) {
                _mensaje('Completa el título y el contenido.');
                return;
              }
              try {
                await _api.post('/publicaciones', {'tipo': tipo, 'titulo': titulo.text.trim(), 'contenido': contenido.text.trim()});
                if (!mounted) return;
                Navigator.pop(dialogContext);
                await _recargar();
                _mensaje('Publicación compartida.');
              } catch (e) {
                _mensaje('No se pudo publicar: $e');
              }
            }, child: const Text('Compartir')),
          ],
        ),
      ),
    );
    titulo.dispose();
    contenido.dispose();
  }

  Future<void> _verSolicitudes(Map<String, dynamic> oportunidad) async {
    try {
      final response = await _api.get('/oportunidades/${oportunidad['id']}/solicitudes');
      final solicitudes = _extraerLista(response);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Solicitudes recibidas'),
          content: SizedBox(
            width: 420,
            child: solicitudes.isEmpty
                ? const Padding(padding: EdgeInsets.all(18), child: Text('Todavía no hay solicitudes.'))
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: solicitudes.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final solicitud = solicitudes[index];
                      final usuario = Map<String, dynamic>.from(solicitud['usuario'] is Map ? solicitud['usuario'] : {});
                      final estado = solicitud['estado']?.toString() ?? 'pendiente';
                      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(child: Text((usuario['nombre']?.toString().isNotEmpty ?? false) ? usuario['nombre'].toString()[0].toUpperCase() : '?')),
                          title: Text('${usuario['nombre'] ?? 'Candidato'} ${usuario['apellido'] ?? ''}'),
                          subtitle: Text('${usuario['carrera'] ?? 'Carrera no indicada'}\nVacante: ${solicitud['requisito']?['perfil'] ?? 'No especificada'}\nEstado: $estado'),
                          isThreeLine: true,
                        ),
                        if (estado == 'pendiente') Row(children: [
                          Expanded(child: OutlinedButton(onPressed: () async {
                            try {
                              await _api.put('/solicitudes/${solicitud['id']}/rechazar', {});
                              if (!mounted) return;
                              Navigator.pop(dialogContext);
                              _mensaje('Solicitud rechazada.');
                              await _recargar();
                            } catch (e) { _mensaje('Error: $e'); }
                          }, child: const Text('Rechazar'))),
                          const SizedBox(width: 8),
                          Expanded(child: FilledButton(onPressed: () async {
                            try {
                              await _api.put('/solicitudes/${solicitud['id']}/aceptar', {});
                              if (!mounted) return;
                              Navigator.pop(dialogContext);
                              _mensaje('Integrante aceptado y agregado al círculo del proyecto.');
                              await _recargar();
                            } catch (e) { _mensaje('No se pudo aceptar: $e'); }
                          }, child: const Text('Aceptar'))),
                        ]),
                      ]);
                    },
                  ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cerrar'))],
        ),
      );
    } catch (e) {
      _mensaje('No se pudieron cargar las solicitudes. Si no eres quien publicó, no tendrás permiso para verlas.');
    }
  }

  Future<void> _solicitar(Map<String, dynamic> oportunidad) async {
    final id = oportunidad['id'];
    final requisitos = (oportunidad['requisitos'] as List? ?? [])
        .whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    if (requisitos.isEmpty) {
      _mensaje('Esta oportunidad todavía no tiene vacantes configuradas.');
      return;
    }
    int requisitoId = requisitos.first['id'] as int;
    final mensaje = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Solicitar unirme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: requisitoId,
                decoration: const InputDecoration(labelText: 'Vacante'),
                items: requisitos.map((r) => DropdownMenuItem<int>(value: r['id'] as int, child: Text('${r['perfil']} (${r['cantidad']} vacantes)'))).toList(),
                onChanged: (v) { if (v != null) setDialogState(() => requisitoId = v); },
              ),
              const SizedBox(height: 12),
              TextField(controller: mensaje, maxLines: 3, decoration: const InputDecoration(labelText: 'Mensaje para quien publica (opcional)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
            FilledButton(onPressed: () async {
              try {
                await _api.post('/oportunidades/$id/solicitar', {'requisito_id': requisitoId, 'mensaje': mensaje.text.trim()});
                if (!mounted) return;
                Navigator.pop(dialogContext);
                _mensaje('Solicitud enviada correctamente.');
              } catch (e) {
                _mensaje('No se pudo enviar la solicitud: $e');
              }
            }, child: const Text('Enviar solicitud')),
          ],
        ),
      ),
    );
    mensaje.dispose();
  }

  void _mensaje(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Widget _encabezado(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF7138F4), Color(0xFFD33BA5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Comunidad NexusMeet', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Comparte ideas, encuentra talento y crea equipos.', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF7138F4)),
            onPressed: _crearPublicacion,
            icon: const Icon(Icons.edit_outlined), label: const Text('Publicar'),
          )),
          const SizedBox(width: 9),
          Expanded(child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .18), foregroundColor: Colors.white),
            onPressed: _crearOportunidad,
            icon: const Icon(Icons.group_add_outlined), label: const Text('Buscar equipo'),
          )),
        ]),
      ]),
    );
  }

  Widget _oportunidadCard(Map<String, dynamic> item) {
    final publicacion = Map<String, dynamic>.from(item['publicacion'] is Map ? item['publicacion'] : {});
    final usuario = Map<String, dynamic>.from(publicacion['usuario'] is Map ? publicacion['usuario'] : {});
    final requisitos = (item['requisitos'] as List? ?? []).whereType<Map>().toList();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: .55))),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: Icon(Icons.rocket_launch, color: theme.colorScheme.primary)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${usuario['nombre'] ?? 'Estudiante'} ${usuario['apellido'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('Oportunidad · ${item['modalidad'] ?? 'Modalidad no indicada'}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ])),
            const Icon(Icons.more_horiz),
          ]),
          const SizedBox(height: 14),
          Text(publicacion['titulo']?.toString() ?? 'Oportunidad', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 7),
          Text(publicacion['contenido']?.toString() ?? '', maxLines: 5, overflow: TextOverflow.ellipsis),
          if (requisitos.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Perfiles que busca', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: requisitos.map((r) => Chip(
              avatar: const Icon(Icons.person_search, size: 17),
              label: Text('${r['perfil']} · ${r['cantidad']}'),
              visualDensity: VisualDensity.compact,
            )).toList()),
          ],
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => _solicitar(item), icon: const Icon(Icons.send_outlined), label: const Text('Solicitar'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.tonalIcon(onPressed: () => _verSolicitudes(item), icon: const Icon(Icons.people_alt_outlined), label: const Text('Candidatos'))),
          ]),
        ]),
      ),
    );
  }

  Widget _publicacionCard(Map<String, dynamic> item) {
    final usuario = Map<String, dynamic>.from(item['usuario'] is Map ? item['usuario'] : {});
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14), elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: .55))),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [CircleAvatar(child: Text((usuario['nombre']?.toString().isNotEmpty ?? false) ? usuario['nombre'].toString()[0].toUpperCase() : 'N')), const SizedBox(width: 10), Expanded(child: Text('${usuario['nombre'] ?? 'Usuario'} ${usuario['apellido'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))), Chip(label: Text(item['tipo']?.toString() ?? 'Publicación'))]),
        const SizedBox(height: 12),
        Text(item['titulo']?.toString() ?? '', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(item['contenido']?.toString() ?? ''),
      ])),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(onPressed: _crearOportunidad, icon: const Icon(Icons.add), label: const Text('Publicar')),
      body: SafeArea(child: FutureBuilder<_FeedData>(
        future: _feed,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError && !snapshot.hasData) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size: 48), const SizedBox(height: 12), const Text('No se pudo cargar la comunidad'), Text('${snapshot.error}', textAlign: TextAlign.center), const SizedBox(height: 12), FilledButton(onPressed: _recargar, child: const Text('Reintentar'))])));
          final data = snapshot.data ?? _FeedData([], []);
          final publicaciones = data.publicaciones.where((p) => p['tipo'] != 'oportunidad').toList();
          final mostrarOportunidades = _filtro == 0 || _filtro == 2;
          final mostrarPublicaciones = _filtro == 0 || _filtro == 1;
          return RefreshIndicator(onRefresh: _recargar, child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
            _encabezado(context),
            const SizedBox(height: 18),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              ChoiceChip(label: const Text('Todo'), selected: _filtro == 0, onSelected: (_) => setState(() => _filtro = 0)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Publicaciones'), selected: _filtro == 1, onSelected: (_) => setState(() => _filtro = 1)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Oportunidades'), selected: _filtro == 2, onSelected: (_) => setState(() => _filtro = 2)),
            ])),
            const SizedBox(height: 16),
            if (mostrarOportunidades && data.oportunidades.isNotEmpty) ...[
              Text('Encuentra tu próximo equipo', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...data.oportunidades.map(_oportunidadCard),
            ],
            if (mostrarPublicaciones && publicaciones.isNotEmpty) ...[
              Text('Publicaciones de la comunidad', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...publicaciones.map(_publicacionCard),
            ],
            if ((mostrarOportunidades ? data.oportunidades.isEmpty : true) && (mostrarPublicaciones ? publicaciones.isEmpty : true))
              Padding(padding: const EdgeInsets.only(top: 50), child: Column(children: [Icon(Icons.dynamic_feed_outlined, size: 58, color: theme.colorScheme.primary), const SizedBox(height: 12), const Text('Todavía no hay publicaciones', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const SizedBox(height: 6), const Text('Sé el primero en compartir una idea o buscar colaboradores.', textAlign: TextAlign.center)])),
          ]));
        },
      )),
    );
  }
}

class _FeedData {
  final List<Map<String, dynamic>> publicaciones;
  final List<Map<String, dynamic>> oportunidades;
  const _FeedData(this.publicaciones, this.oportunidades);
}
