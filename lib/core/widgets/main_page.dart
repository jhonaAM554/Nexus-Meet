import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/usuario_model.dart';

import '../language/language_provider.dart';

import 'app_drawer.dart';
import 'app_header.dart';

import '../../features/home/pages/home_page.dart';
import '../../features/comunidad/pages/comunidad_page.dart';
import '../../features/explorar/pages/explorar_page.dart';
import '../../features/circulos/pages/circulos_page.dart';
import '../../features/notificaciones/pages/notificaciones_page.dart';
import '../../features/perfil/pages/perfil_page.dart';
import '../../features/configuracion/pages/configuracion_page.dart';
import '../../features/eventos/pages/eventos_generales_page.dart';
import '../../features/materiales/pages/materiales_generales_page.dart';
import '../../features/gastos/pages/gastos_generales_page.dart';
import '../../features/sensores/pages/sensores_page.dart';

class MainPage extends StatefulWidget {
  final UsuarioModel usuario;

  const MainPage({super.key, required this.usuario});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Widget> _pages;

  int _currentIndex = 0;

  int _paginaAnterior = 0;

  bool _desdeDrawer = false;

  DateTime? _ultimaSalida;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomePage(), // 0

      const ComunidadPage(), // 1

      const ExplorarPage(), // 2

      const CirculosPage(), // 3

      const NotificacionesPage(), // 4

      PerfilPage(usuario: widget.usuario), // 5

      const EventosGeneralesPage(), // 6

      const MaterialesGeneralesPage(), // 7

      const GastosGeneralesPage(), // 8

      const ConfiguracionPage(), // 9

      const SensoresPage(), // 10
    ];
  }

  String _tituloPagina(LanguageProvider language) {
    switch (_currentIndex) {
      case 0:
        return 'NexusMeet';

      case 1:
        return 'Comunidad';

      case 2:
        return language.tr('explore');

      case 3:
        return language.tr('circles');

      case 4:
        return language.tr('notifications');

      case 5:
        return language.tr('profile');

      case 6:
        return language.tr('events');

      case 7:
        return language.tr('materials');

      case 8:
        return language.tr('expenses');

      case 9:
        return language.tr('settings');

      case 10:
        return language.tr('sensors');

      default:
        return 'NexusMeet';
    }
  }

  void cambiarPagina(int index) {
    if (index < 0 || index >= _pages.length) {
      return;
    }

    Navigator.pop(context);

    setState(() {
      _paginaAnterior = _currentIndex;

      _currentIndex = index;

      _desdeDrawer = index > 5;
    });

    _ultimaSalida = null;
  }

  void _cambiarPaginaPrincipal(int index) {
    if (index < 0 || index > 5) {
      return;
    }

    setState(() {
      _paginaAnterior = _currentIndex;

      _currentIndex = index;

      _desdeDrawer = false;
    });

    _ultimaSalida = null;
  }

  void _abrirNotificaciones() {
    setState(() {
      _paginaAnterior = _currentIndex;

      _currentIndex = 4;

      _desdeDrawer = false;
    });

    _ultimaSalida = null;
  }

  void _volverAtras() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.pop(context);

      _ultimaSalida = null;

      return;
    }

    if (_desdeDrawer) {
      setState(() {
        _currentIndex = (_paginaAnterior >= 0 && _paginaAnterior <= 5)
            ? _paginaAnterior
            : 0;

        _desdeDrawer = false;
      });

      _ultimaSalida = null;

      return;
    }

    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;

        _desdeDrawer = false;
      });

      _ultimaSalida = null;

      return;
    }

    _salirAplicacion();
  }

  void _salirAplicacion() {
    final ahora = DateTime.now();

    final confirmar =
        _ultimaSalida == null ||
        ahora.difference(_ultimaSalida!) > const Duration(seconds: 2);

    if (confirmar) {
      _ultimaSalida = ahora;

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<LanguageProvider>().tr('exit_confirm')),

          duration: const Duration(seconds: 2),
        ),
      );

      return;
    }

    _ultimaSalida = null;

    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();

    final mostrarNavegacion = _currentIndex >= 0 && _currentIndex <= 5;

    return PopScope(
      canPop: false,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _volverAtras();
        }
      },

      child: Scaffold(
        key: _scaffoldKey,

        drawer: AppDrawer(
          usuario: widget.usuario,

          paginaActual: _currentIndex,

          onCambiarPagina: cambiarPagina,
        ),

        appBar: AppHeader(
          title: _tituloPagina(language),

          onMenuPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },

          onNotificationsPressed: _abrirNotificaciones,
        ),

        body: IndexedStack(index: _currentIndex, children: _pages),

        bottomNavigationBar: mostrarNavegacion
            ? NavigationBar(
                selectedIndex: _currentIndex,

                onDestinationSelected: _cambiarPaginaPrincipal,

                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),

                    selectedIcon: const Icon(Icons.home),

                    label: language.tr('home'),
                  ),

                  NavigationDestination(
                    icon: const Icon(Icons.dynamic_feed_outlined),
                    selectedIcon: const Icon(Icons.dynamic_feed),
                    label: 'Comunidad',
                  ),

                  NavigationDestination(
                    icon: const Icon(Icons.search),

                    selectedIcon: const Icon(Icons.search_rounded),

                    label: language.tr('explore'),
                  ),

                  NavigationDestination(
                    icon: const Icon(Icons.groups_outlined),

                    selectedIcon: const Icon(Icons.groups),

                    label: language.tr('circles'),
                  ),

                  NavigationDestination(
                    icon: const Icon(Icons.notifications_outlined),

                    selectedIcon: const Icon(Icons.notifications),

                    label: language.tr('notifications'),
                  ),

                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),

                    selectedIcon: const Icon(Icons.person),

                    label: language.tr('profile'),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}
