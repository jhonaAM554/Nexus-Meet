import 'package:flutter/material.dart';

import '../../../services/circulo_service.dart';

class CrearCirculoPage extends StatefulWidget {
  const CrearCirculoPage({super.key});

  @override
  State<CrearCirculoPage> createState() => _CrearCirculoPageState();
}

class _CrearCirculoPageState extends State<CrearCirculoPage> {
  final _formKey = GlobalKey<FormState>();

  final nombreController = TextEditingController();
  final descripcionController = TextEditingController();
  final cursoController = TextEditingController();
  final maxController = TextEditingController(text: "20");

  final CirculoService service = const CirculoService();

  bool cargando = false;

  String tipo = "estudio";

  @override
  void dispose() {
    nombreController.dispose();
    descripcionController.dispose();
    cursoController.dispose();
    maxController.dispose();
    super.dispose();
  }

  Future<void> crearCirculo() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      final circuloCreado = await service.crearCirculo(
        nombre: nombreController.text.trim(),
        descripcion: descripcionController.text.trim(),
        tipo: tipo,
        curso: cursoController.text.trim(),
        maxMiembros: int.parse(maxController.text),
      );

      if (!mounted) return;

      await mostrarCodigoInvitacion(circuloCreado.codigoInvitacion);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  Future<void> mostrarCodigoInvitacion(String? codigo) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded),
              SizedBox(width: 10),
              Expanded(child: Text('Círculo creado')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Comparte este código para que otras personas puedan unirse:',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SelectableText(
                  codigo == null || codigo.isEmpty
                      ? 'Código no disponible'
                      : codigo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Crear círculo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.groups_rounded,
                        color: colors.onPrimary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nueva comunidad',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Completa los datos para crear tu círculo.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              Text(
                'Información principal',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: nombreController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Nombre del círculo',
                  hintText: 'Ejemplo: Grupo de Cálculo',
                  prefixIcon: const Icon(Icons.groups_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el nombre del círculo';
                  }

                  if (value.trim().length < 3) {
                    return 'El nombre debe tener al menos 3 caracteres';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descripcionController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Describe el objetivo del círculo',
                  alignLabelWithHint: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 65),
                    child: Icon(Icons.description_outlined),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa una descripción';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: cursoController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Curso',
                  hintText: 'Ejemplo: Cálculo Vectorial',
                  prefixIcon: const Icon(Icons.school_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el nombre del curso';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              Text(
                'Tipo de círculo',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'estudio',
                    icon: Icon(Icons.school_outlined),
                    label: Text('Estudio'),
                  ),
                  ButtonSegment<String>(
                    value: 'comida',
                    icon: Icon(Icons.restaurant_outlined),
                    label: Text('Comida'),
                  ),
                ],
                selected: {tipo},
                onSelectionChanged: cargando
                    ? null
                    : (seleccion) {
                        setState(() {
                          tipo = seleccion.first;
                        });
                      },
              ),

              const SizedBox(height: 24),

              Text(
                'Capacidad',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: maxController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Máximo de miembros',
                  hintText: 'Ejemplo: 20',
                  prefixIcon: const Icon(Icons.people_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa la cantidad máxima';
                  }

                  final cantidad = int.tryParse(value);

                  if (cantidad == null) {
                    return 'Ingresa un número válido';
                  }

                  if (cantidad < 2) {
                    return 'El círculo debe permitir al menos 2 miembros';
                  }

                  if (cantidad > 100) {
                    return 'El máximo permitido es 100';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: cargando ? null : crearCirculo,
                  icon: cargando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.add_circle_outline),
                  label: Text(
                    cargando ? 'Creando círculo...' : 'Crear círculo',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
